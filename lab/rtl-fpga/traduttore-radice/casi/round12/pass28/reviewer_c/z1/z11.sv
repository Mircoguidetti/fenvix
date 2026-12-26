module _a(input [3:0] x, input [0:1] s, output [3:0] y); assign y = x + {s, s}; endmodule










module z11(input clk, rst_n, input [7:0] a, output logic [7:0] o); typedef enum logic [1:0] {I, R, W, D} st; st s, n; always_comb begin n = s; unique case (s) I: if (a[0]) n = R; R: n = a[1] ? W : R; W: n = st'(a[3:2]); D: n = I; endcase end always_ff @(posedge clk or negedge rst_n) if (!rst_n) s <= I; else s <= n; always_ff @(posedge clk) o <= {s.next(), n, s, 2'b0} ^ s.num(); endmodule









