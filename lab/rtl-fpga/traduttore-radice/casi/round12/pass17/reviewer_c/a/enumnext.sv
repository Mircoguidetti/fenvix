module t(input clk, input [2:0] a, output logic [2:0] o); typedef enum logic [2:0] {A=1,B=3,C=6} e; e x; always_ff @(posedge clk) x <= a[0] ? x.next : e'(a); assign o = x; endmodule
