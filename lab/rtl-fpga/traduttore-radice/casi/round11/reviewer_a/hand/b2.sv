//// pr1
module pr1(input clk, rst_n, input [3:0] d, output reg [3:0] q, output reg f); reg r2; always @(posedge clk) r2 <= rst_n; always @(posedge clk or negedge r2) if (!r2) q <= 0; else q <= $past(d); endmodule
//// pr2
module pr2(input clk, rst_n, input [3:0] d, output reg [3:0] q, output reg f); reg r2; always @(posedge clk) r2 <= rst_n; always @(posedge clk or negedge r2) if (!r2) f <= 0; else f <= $rose(d[0]); endmodule
//// pr3
module pr3(input clk, rst_n, input [3:0] d, output reg [3:0] q, output reg f); reg r2; always @(posedge clk) r2 <= rst_n; always @(posedge clk or negedge r2) if (!r2) f <= 0; else f <= $changed(d[3:1]); endmodule
//// pr4
module pr4(input clk, rst_n, input [3:0] d, output reg [3:0] q, output reg f); reg r2; always @(posedge clk or negedge rst_n) if (!rst_n) r2 <= 0; else r2 <= 1; always @(posedge clk or negedge r2) if (!r2) q <= 0; else q <= $past(d); endmodule
//// pr5
module pr5(input clk, rst_n, input [3:0] d, output reg [3:0] q, output reg f); reg r2; reg [3:0] c; always @(posedge clk) c <= c + d; always @(posedge clk or negedge rst_n) if (!rst_n) r2 <= 0; else r2 <= 1; always @(posedge clk or negedge r2) if (!r2) q <= 0; else q <= $past(c); endmodule
