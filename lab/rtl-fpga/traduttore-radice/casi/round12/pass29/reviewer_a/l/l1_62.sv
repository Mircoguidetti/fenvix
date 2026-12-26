module l1_62(input clk, input e0, input e1, input [3:0] d, output [15:0] o, output logic [7:0] q);
 logic [1:0] r1, r2; logic [3:0] dr, l; always_ff @(posedge clk) begin r1 <= d[1:0]; r2 <= d[3:2] ^ {e0, e1}; dr <= d + dr; end
 wire [1:0] w2; assign w2 = e0 ? r1 : r2;
 wire [11:0] x; assign x = 12'({l[0], w2, l[3:1]});
 wire y; assign y = (e0 ? r1 : r2) == 2'd1;
 always_latch if (y) l = dr + 4'(w2);
 logic [3:0] m; always_latch if (!clk) m = l ^ dr;
 assign o = 16'({m, l, x[7:0]}); always_ff @(posedge clk) q <= {l, m} ^ x[7:0];
endmodule
