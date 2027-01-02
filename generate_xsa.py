#!/usr/bin/env python3

import os
import sys
from datetime import datetime, timezone

def make_gitignore(path):
  f = open(path+"/.gitignore", "w")
  f.write("*\n")
  f.close()


def remove_dir(path):

  if not os.path.isdir(path):
    return

  for root, dirs, files in os.walk(path, topdown=False):
    for name in files:
      os.remove(os.path.join(root, name))
    for name in dirs:
      full = os.path.join(root, name)
      if os.path.islink(full):
        os.unlink(full)  # remove the link, not its target
      else:
        os.rmdir(full)
  os.rmdir(path)

if __name__ == "__main__":

  SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))+"/"
  TULIP = SCRIPT_DIR[0:SCRIPT_DIR.rfind("/tulip/")+len("/tulip/")]

  clean = False
  for i in range(len(sys.argv)):
    if sys.argv[i] == "-clean": # clean generated products
      clean = True

  if clean:
    remove_dir(SCRIPT_DIR + "setup_products/")
    remove_dir(SCRIPT_DIR + "proj_dir/")
    remove_dir(SCRIPT_DIR + ".Xil/")
    os.system("find \"" + SCRIPT_DIR + "\" -iname \"vivado*.jou\" -delete")
    os.system("find \"" + SCRIPT_DIR + "\" -iname \"vivado*.log\" -delete")
    quit()

  sys.path.append(TULIP+"tulip_tools/scripts/")
  import get_bd_sources

  if os.path.isdir(SCRIPT_DIR + "setup_products/"):
    remove_dir(SCRIPT_DIR + "setup_products/")
  os.makedirs(SCRIPT_DIR + "setup_products/")
  make_gitignore(SCRIPT_DIR + "setup_products/")

  if not os.path.isdir(SCRIPT_DIR + "output_products/"):
    os.makedirs(SCRIPT_DIR + "output_products/")
    make_gitignore(SCRIPT_DIR + "output_products/")
    #remove_dir(SCRIPT_DIR + "output_products/")

  if os.path.isdir(SCRIPT_DIR + "proj_dir/"):
    remove_dir(SCRIPT_DIR + "proj_dir/")
  os.makedirs(SCRIPT_DIR + "proj_dir/")
  make_gitignore(SCRIPT_DIR + "proj_dir/")

  flat_list = get_bd_sources.main(SCRIPT_DIR + "recreate_bd.tcl", SCRIPT_DIR + "setup_products/flat_hdl_list.txt")

  #"--hdl_list"  { incr i; set hdl_list  [file normalize [lindex $argv $i]] }
  #"--bd_tcl"    { incr i; set bd_tcl    [file normalize [lindex $argv $i]] }
  #"--bd_name"   { incr i; set bd_name   [file rootname [file tail [lindex $argv $i]]] }
  #"--xdc"       { incr i; lappend xdc_files [file normalize [lindex $argv $i]] }
  #"--proj_dir"  { incr i; set proj_dir  [file normalize [lindex $argv $i]] }
  #"--proj_name" { incr i; set proj_name [lindex $argv $i] }
  #"--synth"     { set do_synth 1 }
  #"--impl"      { set do_impl  1 }
  #"--bitstream" { set do_bit   1 }
  #"--xsa"       { set do_xsa   1 }
  #"--xsa_file"  { incr i; set xsa_file [file normalize [lindex $argv $i]]; set do_xsa 1 }
  #"--jobs"      { incr i; set jobs [lindex $argv $i] }

  timestamp = datetime.now().strftime("%Y_%m_%d_%H_%M")
  os.makedirs(SCRIPT_DIR + "output_products/"+timestamp+"/")
  os.system("cp " + SCRIPT_DIR + "recreate_bd.tcl " + SCRIPT_DIR + "output_products/" + timestamp + "/recreate_bd.tcl")

  os.system(
    "vivado -mode batch -source " +
    TULIP+"tulip_tools/scripts/create_dab_project.tcl -tclargs " +
    "--hdl_list " + SCRIPT_DIR + "setup_products/flat_hdl_list.txt " +
    "--bd_tcl " + SCRIPT_DIR + "recreate_bd.tcl " +
    "--proj_dir " + SCRIPT_DIR + "proj_dir/ " +
    "--xdc " + SCRIPT_DIR + "dab_4_0_6_pinout.xdc --bitstream --xsa --xsa_file " + SCRIPT_DIR + "output_products/"+timestamp+"/"+timestamp+"_dab.xsa"
  )
