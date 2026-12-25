// The part of uvm_pkg that the access by name needs, to build the random benches in seconds and not minutes. The C code is the
// real one: uvm_hdl_verilator.c of UVM for the chip, uvm_hdl_fnx.cpp for the wrapper.
package uvm_pkg;
`ifndef UVM_HDL_MAX_WIDTH
  `define UVM_HDL_MAX_WIDTH 1024
`endif
  parameter int UVM_HDL_MAX_WIDTH = `UVM_HDL_MAX_WIDTH;
  typedef logic [UVM_HDL_MAX_WIDTH-1:0] uvm_hdl_data_t;
  import "DPI-C" context function int uvm_hdl_check_path(string path);
  import "DPI-C" context function int uvm_hdl_deposit(string path, uvm_hdl_data_t value);
  import "DPI-C" context function int uvm_hdl_force(string path, uvm_hdl_data_t value);
  import "DPI-C" context function int uvm_hdl_release_and_read(string path, inout uvm_hdl_data_t value);
  import "DPI-C" context function int uvm_hdl_release(string path);
  import "DPI-C" context function int uvm_hdl_read(string path, output uvm_hdl_data_t value);
  int errors = 0;
  export "DPI-C" function m__uvm_report_dpi;
  function void m__uvm_report_dpi(int severity, string id, string message, int verbosity, string filename, int line);
    if (severity == 1) $fdisplay(32'h8000_0002, "REPORT 1 %s %s", id, message);      // a warning: not in the lines that are compared
    else begin errors++; $display("REPORT %0d %s %s", severity, id, message); end
  endfunction
endpackage
