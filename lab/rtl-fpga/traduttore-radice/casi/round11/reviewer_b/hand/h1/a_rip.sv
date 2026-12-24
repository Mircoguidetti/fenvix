//C clk=2
module a_rip(input clk, input rst, output [3:0] q); reg [3:0] c; genvar i; generate for (i = 0; i < 4; i = i + 1) begin : g if (i == 0) always @(posedge clk or posedge rst) if (rst) c[0] <= 0; else c[0] <= ~c[0]; else always @(negedge c[i-1] or posedge rst) if (rst) c[i] <= 0; else c[i] <= ~c[i]; end endgenerate assign q = c; endmodule
