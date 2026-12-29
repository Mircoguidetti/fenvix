module clkdiv(input logic clk, rst_n, input logic [1:0] sel, input logic scan_en, scan_clk_sel, input logic [7:0] d, input logic si, output logic [7:0] q, output logic so, output logic [3:0] c);
  logic d2, d4; always_ff @(posedge clk or negedge rst_n) if (!rst_n) d2 <= 0; else d2 <= ~d2; always_ff @(posedge d2 or negedge rst_n) if (!rst_n) d4 <= 0; else d4 <= ~d4;
  logic ck; always_comb begin case (sel) 2'd0: ck = clk; 2'd1: ck = d2; default: ck = d4; endcase end
  wire cks = scan_clk_sel ? clk : ck;
  always_ff @(posedge cks or negedge rst_n) if (!rst_n) q <= 0; else q <= scan_en ? {q[6:0], si} : d; assign so = q[7];
  always_ff @(posedge d4 or negedge rst_n) if (!rst_n) c <= 0; else c <= c + 1;
endmodule
