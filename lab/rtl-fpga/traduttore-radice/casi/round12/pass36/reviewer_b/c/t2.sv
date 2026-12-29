module t2(input clk, input v, input [31:0] a, input [15:0] w, output reg signed [7:0] y, output signed [12:0] s);
logic signed [12:0] t [1:7]; logic signed [11:0] p [4];
for (genvar i=0;i<4;i++) begin always_ff @(posedge clk) if (v) p[i] <= $signed(a[8*i+:8]) * $signed(w[4*i+:4]); assign t[4+i] = p[i]; end
for (genvar i=1;i<4;i++) assign t[i] = t[2*i] + t[2*i+1];
assign s = t[1];
always_ff @(posedge clk) y <= s > 127 ? 127 : s < -128 ? -128 : s[7:0];
endmodule
