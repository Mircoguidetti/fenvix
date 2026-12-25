// fnxk_control by itself, with the wait before the second reset of the generator as short as it goes (control_sweep.cpp)
module control_sweep (
  input  logic clk_f, rst_f, clk_c, locked,
  output logic mmcm_rst, open, dead, lost, clr_f, rst_c
);
  fnxk_control #(.RETRY(10)) dut (.*);
endmodule
