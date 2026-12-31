module lat #(W=8)(input logic g, input logic [W-1:0] d, output logic [W-1:0] q); always_latch if (g) q <= d; endmodule
module t #(D=8, W=8)(input logic clk, rst_n, we, te, input logic [2:0] wa, ra, input logic [W-1:0] d, output logic [W-1:0] q); // latch register file with clock gates
 logic [D-1:0] ge, gc; logic [W-1:0] m [D]; logic [W-1:0] dq; always_ff @(posedge clk or negedge rst_n) if (!rst_n) dq <= 0; else if (we) dq <= d;
 for (genvar i = 0; i < D; i++) begin logic e; always_latch if (!clk) e = (we & wa == i) | te; assign gc[i] = clk & e; lat #(W) u(gc[i], dq, m[i]); end assign q = m[ra];
endmodule
