module k3(input clk, clk2, rst_n, rst2, en, input [7:0] a, b, input [3:0] i, output logic [15:0] q, o);
 logic [2:0] s; always_ff @(posedge clk or negedge rst_n) if (!rst_n) s <= 0; else s <= {s[1:0], 1'b1}; always_ff @(posedge clk or negedge s[2]) if (!s[2]) q <= 5; else q <= q + a; always_ff @(posedge clk2 or negedge s[2]) if (!s[2]) o <= 0; else o <= o ^ q;
endmodule
