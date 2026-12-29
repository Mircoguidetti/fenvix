module t(input clk, input [6:0] i, input [95:0] d, input ld, input [4:0] k, output reg [95:0] sr, output reg [7:0] o, output reg [7:0] cnt, output hit);
  wire [89:0] v = d[89:0]; reg [3:0] nib; always @(posedge clk) begin if (ld) sr <= d; else begin sr[95:64] <= sr[63:32] ^ {27'd0, k}; sr[63:0] <= {sr[31:0], sr[95:64]}; end nib <= v[i +: 4]; o <= {nib, sr[67:64]}; if (o[7:4] == 4'h9 && k == 5'd3) cnt <= cnt + o; end assign hit = cnt == 8'h77 || nib == sr[3:0];
endmodule
