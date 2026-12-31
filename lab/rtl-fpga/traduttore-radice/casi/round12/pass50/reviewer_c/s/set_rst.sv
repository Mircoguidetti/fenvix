
module set_rst (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
always_ff @(posedge clk or negedge rst_n or posedge v) if (!rst_n) y <= 0; else if (v) y <= 16'hffff; else y <= d;
endmodule
