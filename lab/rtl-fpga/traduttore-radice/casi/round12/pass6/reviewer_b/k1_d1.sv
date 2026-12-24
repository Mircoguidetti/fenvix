interface cfg(input logic clk); logic [7:0] k [8]; initial for (int i=0;i<8;i++) k[i] = 8'(i*37+5); function automatic logic [7:0] get(input logic [2:0] x); /* verilator no_inline_task */ return k[x]; endfunction endinterface
module d1(input clk, input [7:0] b, output logic [7:0] y, z); cfg c(clk); logic [2:0] m; assign m = 3'd2; always_ff @(posedge clk) y <= b; assign z = c.get(m); endmodule
