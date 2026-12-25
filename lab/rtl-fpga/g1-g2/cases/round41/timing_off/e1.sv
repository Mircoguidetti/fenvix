package e1_pkg;
localparam logic [7:0] V = 8;
task automatic tick(ref logic c); @(negedge c); endtask
endpackage
module e1(input logic clk, input logic [7:0] d, output logic [7:0] q);
e1_reg r(.clk, .d, .q);
endmodule
