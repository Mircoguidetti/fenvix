// Tells uvm_hdl_fnx.cpp how many bits a uvm_hdl_data_t has (+define+UVM_HDL_MAX_WIDTH): C cannot see it, and a longer register
// would be written after the end of the bench's variable. Compile it after uvm_pkg.
package fnx_uvm;
  import "DPI-C" function int fnx_uvm_width(input int bits);
  int width = fnx_uvm_width($bits(uvm_pkg::uvm_hdl_data_t));
endpackage
