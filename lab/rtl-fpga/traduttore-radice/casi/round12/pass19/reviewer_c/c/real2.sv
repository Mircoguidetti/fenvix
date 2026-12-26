module lane #(parameter int LANE = 0) (input [15:0] cfg, input [7:0] d, output reg [7:0] q);
  always_comb case (cfg[LANE*8 +: 8]) 8'h00: q = 0; 8'h01: q = d; default: q = ~d; endcase
endmodule
module t(input [7:0] d, output [7:0] q0, q1, q2);
  lane #(0) a(16'h0201, d, q0); lane #(1) b(16'h0201, d, q1); lane #(2) c(16'h0201, d, q2);
endmodule
