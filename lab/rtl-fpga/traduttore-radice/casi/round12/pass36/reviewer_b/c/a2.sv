module mac #(parameter W=8, parameter A=24)(input clk, input rst_n, input en, input clr, input signed [W-1:0] a, b, output reg signed [A-1:0] acc, output sat);
 wire signed [2*W-1:0] p = a*b; wire signed [A:0] s = acc + p;
 localparam signed [A-1:0] MX = {1'b0,{(A-1){1'b1}}}, MN = {1'b1,{(A-1){1'b0}}};
 assign sat = s > MX || s < MN;
 always @(posedge clk or negedge rst_n) if (!rst_n) acc <= 0; else if (clr) acc <= p; else if (en) acc <= s > MX ? MX : s < MN ? MN : s[A-1:0];
endmodule
module a2(input clk, rst_n, input [3:0] en, input clr, input [31:0] a, b, output [95:0] acc, output [3:0] sat, output reg signed [25:0] tot);
 genvar i; generate for (i=0;i<4;i=i+1) begin: g mac u(.clk(clk),.rst_n(rst_n),.en(en[i]),.clr(clr),.a(a[8*i+:8]),.b(b[8*i+:8]),.acc(acc[24*i+:24]),.sat(sat[i])); end endgenerate
 integer k; reg signed [25:0] t;
 always @* begin t = 0; for (k=0;k<4;k=k+1) t = t + $signed(acc[24*k+:24]); end
 always @(posedge clk) tot <= t >>> 1;
endmodule
