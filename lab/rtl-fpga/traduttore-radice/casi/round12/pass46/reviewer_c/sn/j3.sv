// a function that does not give its result on a path, and a wide memory with byte lanes
module j3(input clk, we, input [2:0] a, r, input [15:0] be, input [127:0] d, input [4:0] s, output logic [127:0] q, output logic [7:0] y, output logic [6:0] t);
  logic [127:0] m [6]; always_ff @(posedge clk) begin if (we && a < 6) for (int i = 0; i < 16; i++) if (be[i]) m[a][8*i +: 8] <= d[8*i +: 8]; if (r < 6) q <= m[r]; end
  assign y = q[s * 8 +: 8]; assign t = s < 16 ? 7'(s) * 7'd8 : 7'd3;
endmodule
