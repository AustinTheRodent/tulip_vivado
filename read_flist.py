#!/usr/bin/env python3

import os
import sys
import json

HELP = """\
Usage: read_flist.py -f <list.f> [-G NAME=VALUE ...] [-J <out.json>] [-h]

Expand a .f file list, including any nested lists, and print one
"<file> [arg ...]" line per source. Sub-lists are printed before the sources
of the list that includes them, and repeated lines are removed.

Options:
  -f <list.f>      top-level file list to read (required)
  -G NAME=VALUE    replace ${NAME} and $NAME with VALUE in the lists (repeatable)
  -J <out.json>    also write the nested list structure to a JSON file
  -h               show this help and exit

File list syntax:
  <file> [arg ...]   source file; create_dab_project.tcl uses the first arg as
                     the library
  -f <list.f>        include another file list
  -setarg <arg>      add <arg> to every source that follows, including those in
                     nested lists, until a matching -endarg
  -endarg [<arg>]    stop adding <arg>, or the most recent -setarg if no <arg>
                     is given
  # comment          ignored, also at the end of a line

Example:
  read_flist.py -f top_files.f -G TULIP=/path/to/tulip -J flist.json
"""


# Read one file list into flist_dict, recursing into any nested -f lists:
#   "LIST"      : path of this list
#   "SOURCES"   : {file: {"args": [arg, ...]}}
#   "SUB_LISTS" : {list path: nested dict with these same three keys}
# global_vars is a list of [text, replacement] pairs, e.g. ["${TULIP}", "/path"].
#
# The set_args default list is shared between calls on purpose: a -setarg stays
# active across lists, and across separate read_flist() calls, until -endarg.
def read_flist(flist_dict, fname, global_vars=None, set_args = []):
  flist_dict["LIST"] = fname
  flist_dict["SOURCES"] = {}
  flist_dict["SUB_LISTS"] = {}
  lines = open(fname, "r").readlines()
  sub_list_count = 0
  for line in lines:
    line = line.split("#", 1)[0].strip() # remove comments and whitespace
    if len(line) > 0:

      # expand variables such as ${TULIP}
      if global_vars != None:
        for gv in global_vars:
          line = line.replace(gv[0], gv[1])

      line_args = line.split()
      if line_args[0] == "-f":
        flist_dict["SUB_LISTS"][line_args[1]] = {}
        sub_list_count += 1
        read_flist(flist_dict["SUB_LISTS"][line_args[1]], line_args[1], global_vars, set_args)
      elif line_args[0] == "-setarg":
        set_args.append(line_args[1])
      elif line_args[0] == "-endarg":
        # stop if there is no open -setarg for this -endarg to close
        if len(set_args) == 0 or (len(line_args) > 1 and line_args[1] not in set_args):
          print("Error: \"%s\" has no matching -setarg in %s" % (line, fname), file=sys.stderr)
          sys.exit(1)
        if len(line_args) == 1:
          set_args.pop()
        else:
          set_args.remove(line_args[1])
      else:
        # source file: its own args come first, then any active -setarg args
        flist_dict["SOURCES"][line_args[0]] = {"args" : []}
        if len(line_args) > 1:
          flist_dict["SOURCES"][line_args[0]]["args"] = line_args[1:]
        for set_arg in set_args:
          flist_dict["SOURCES"][line_args[0]]["args"].append(set_arg)


# Append "<file> [arg ...]" lines to flat_list. Sub-lists go first so that
# dependencies come before the files that use them. A file that appears again
# with different args is a different line, so it is kept.
def flatten_list(flist_dict, flat_list):
  for f in flist_dict["SUB_LISTS"]:
    flatten_list(flist_dict["SUB_LISTS"][f], flat_list)
  for s in flist_dict["SOURCES"]:
    l = s
    for a in flist_dict["SOURCES"][s]:
      for arg in flist_dict["SOURCES"][s][a]:
        l += " %s" % arg
    if l not in flat_list:
      flat_list.append(l)


def main(flist_dict, fname, global_vars=None):
  if global_vars != None:
    # Sort global variables, longest first
    global_vars.sort(key=lambda gv: len(gv[0]), reverse=True)
  read_flist(flist_dict, fname, global_vars)


if __name__ == "__main__":

  flist_fname = None
  json_fname = None
  global_vars=[]

  for i in range(len(sys.argv)):
    if sys.argv[i] == "-h":
      print(HELP, end="")
      sys.exit(0)
    elif sys.argv[i] == "-f":
      flist_fname = sys.argv[i+1]
    elif sys.argv[i] == "-J":
      json_fname = sys.argv[i+1]
    elif sys.argv[i] == "-G":
      # NAME=VALUE is stored as ["${NAME}", "VALUE"] and ["$NAME", "VALUE"]
      gv = sys.argv[i+1].split("=")
      gv1 = "${%s}" % gv[0]
      gv2 = "$%s" % gv[0]
      global_vars.append([gv1, gv[1]])
      global_vars.append([gv2, gv[1]])

  if flist_fname == None:
    print("Error: no file list given, use -f <list.f> (-h for help)", file=sys.stderr)
    sys.exit(1)

  if len(global_vars) == 0:
    global_vars = None

  flist_dict = {}

  main(flist_dict, flist_fname, global_vars)
  flat_list = []
  flatten_list(flist_dict, flat_list)
  for l in flat_list:
    print(l)

  if json_fname != None:
    text = json.dumps(flist_dict, indent=2)
    with open(json_fname, "w", encoding="utf-8") as out:
      out.write(text + "\n")