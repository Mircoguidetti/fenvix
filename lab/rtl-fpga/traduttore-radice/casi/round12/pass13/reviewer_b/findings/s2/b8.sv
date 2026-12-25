module b8(input clk, input rst, input [7:0] a, output logic [7:0] q); typedef enum logic [1:0] {A,B,C,D} st; st s, n; always_ff @(posedge clk or posedge rst) if (rst) s <= A; else s <= n;
 always_comb begin n = s; unique case (s) A: if (a[0]) n = B; B: n = a[1] ? C : A; C: n = D; default: n = st'(a[3:2]); endcase end
 always_ff @(posedge clk) case (1'b1) s==A: q <= a; s==B: q <= q + 1; s==C: q <= {q[6:0], q[7]}; endcase endmodule
