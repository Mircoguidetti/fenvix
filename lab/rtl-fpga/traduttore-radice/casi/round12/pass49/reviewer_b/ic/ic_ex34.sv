//C clk=2
module ic_ex34(input clk, input signed [6:0] a0, input [2:0] a1, input [64:0] a2, input signed [0:0] a3, output [7:0] ow0, output [69:0] ow2, output [31:0] ow5, output [63:0] ow6);
  logic signed [7:0] w0; assign w0 = (-({6'(a1), a0[4:3]}));
  logic [15:0] w1; always_comb begin w1 = (((~{16{a3[0]}}) & ({16{(|15'(a2 >> 10))}} % 16'd2)) | (16'd1 + 16'(w0))); if (((a1[0] ^ ~a3[0]) && (6'(a0 >> 0) == 6'(a3)))) w1 = 16'(a1); end
  logic signed [69:0] w2; always_comb begin w2 = (70'(a3) ^ ((((~a1[0] & (~a2[62] && !a2[13])) ^ a2[25]) ? {~37'd2, 33'(a1)} : 70'(w1)) + ((a3[0] & ~a0[4]) ? 70'($signed(a2) >>> 3) : (70'(w0) >>> 2)))); if ((a2[58:27] > 32'd1)) w2 = 70'(w1); end
  logic [15:0] w3; always_comb begin w3 = (~{(10'(!w0[1]) + {7'(a1), w2[34:32]}), (6'(~w0[6]) + (6'd29 | 6'(w0 >> 1)))}); if (w0[2]) w3 = (16'((!w1[3] & (a0[4:2] < a1[2:0]))) - a2[44:29]); end
  logic [0:0] w4; always_comb begin w4 = (!a0[3] ? (w3[12:11] != {2{1'b1}}) : (a0[2] ? ~w2[38] : (a0[4] && (~w1[2] ? ~w2[26] : w2[4])))); if ((((^w2[64:37]) ~^ a1[1]) ^ (w3[15] || w3[6]))) w4 = ((a2[45:45] >> 5'(a1)) >> 7'(w3 >> 7)); end
  logic [31:0] w5; assign w5 = ((((32'd1 / 32'd82) >>> 32) & ((-(32'(w3))) >>> 28)) + a2[47:16]);
  logic signed [63:0] w6; always_comb begin w6 = (~(64'(w1) | {(~~43'd2), (a3[0] ? a2[57:37] : 21'(w0))})); if (a2[62]) w6 = {(23'(w4) / 23'd14), (41'(a1) ^ ((-(41'(w5))) & ((w3[15:0] != 16'd1) ? ~41'd0 : 41'd0)))}; end
  assign ow0 = w0, ow2 = w2, ow5 = w5, ow6 = w6;
endmodule
