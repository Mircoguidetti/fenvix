module cntr #(parameter W=8)(input clk, rst, en, output logic [W-1:0] q); always_ff @(posedge clk) if (rst) q <= 0; else if (en) q <= q + 1; endmodule
module dw6(input clk, rst, input en, input [7:0] a, output [7:0] y, output [7:0] z, output [31:0] n, output [7:0] y2);
 wire [7:0] p, q; cntr c0(clk, rst, en, p); cntr c1(clk, rst, en, q); assign y = p / q; assign z = (p + a) / (q + a);
 logic signed [31:0] r1, r2; always_ff @(posedge clk) begin r1 <= {a, 24'h0}; r2 <= {a,24'h0}; end assign n = r1 / r2;
 logic [7:0] s[2]; always_ff @(posedge clk) for (int i=0;i<2;i++) s[i] <= a; assign y2 = s[0] / s[1];
endmodule
