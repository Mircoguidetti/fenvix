module n14(input clk, rst_n, en, input [7:0] a, b, input signed [7:0] s, t, input [3:0] i, output logic [15:0] q, o);
 logic c2, c3; always_ff @(posedge clk or negedge rst_n) if (!rst_n) c2 <= 0; else c2 <= ~c2; always_ff @(posedge c2 or negedge rst_n) if (!rst_n) c3 <= 0; else c3 <= ~c3; always_ff @(posedge c3) q <= q + a; always_ff @(negedge c2) o <= q;
endmodule
