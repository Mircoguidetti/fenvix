module k8(input clk, clk2, rst_n, rst2, en, input [7:0] a, b, input [3:0] i, output logic [15:0] q, o);
 logic [3:0] c; always_ff @(posedge clk or negedge rst_n) if (!rst_n) c <= 0; else c <= c == 9 ? 0 : c + 1; logic dv; always_ff @(posedge clk) dv <= c < 5; always_ff @(posedge dv) q <= q + 1; always_ff @(posedge clk iff dv) o <= o + a;
endmodule
