module v1(input clk, input rst, input v, input [7:0] a, output logic [7:0] c, output logic [15:0] r);
 always_ff @(posedge clk) if (rst) c <= 0; else if (v) c++;
 always_ff @(posedge clk) if (rst) r <= 0; else r <= r + c;
endmodule
