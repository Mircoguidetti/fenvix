module ram #(parameter D=8, W=8)(input clk, we, input [$clog2(D)-1:0] a, input [W-1:0] d, output logic [W-1:0] q); logic [W-1:0] m[D]; always_ff @(posedge clk) begin if (we) m[a] <= d; q <= m[a]; end endmodule
module m2(input clk, input [3:0] we, input [5:0] a, input [31:0] d, output logic [31:0] q, output [7:0] pq);
 wire [31:0] r[4]; logic [1:0] s; for (genvar b=0;b<4;b++) for (genvar l=0;l<4;l++) ram #(16, 8) u(.clk, .we(we[l] && a[5:4] == b), .a(a[3:0]), .d(d[8*l+:8]), .q(r[b][8*l+:8]));
 always_ff @(posedge clk) s <= a[5:4]; assign q = r[s]; assign pq = m2.r[~s][7:0];
endmodule
