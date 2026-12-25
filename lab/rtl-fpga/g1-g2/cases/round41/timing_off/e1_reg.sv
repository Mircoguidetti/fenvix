// verilator timing_off
module e1_reg(input logic clk, input logic [7:0] d, output logic [7:0] q);
always @(posedge clk) q <= d;
endmodule
