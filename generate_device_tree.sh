#!/bin/bash

source /tools/Xilinx/2025.2/Vivado/settings64.sh
XSA=$HOME/tulip/vivado_proj/dab_4_0_6/tulip_dsp/output_products/2026_12_23_16_53/2026_12_23_16_53_dab.xsa
sdtgen -eval "set_dt_param -xsa $XSA -dir $HOME/yocto/edf/sdt_dab -board_dts zynqmp-smk-k26-reva; generate_sdt"
ls ~/yocto/edf/sdt_dab
grep -n include ~/yocto/edf/sdt_dab/system-top.dts
