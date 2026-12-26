//# d
module t(input clk, input [7:0] a, output reg [7:0] o); reg [1:0] s, n; parameter A=0,B=1,C=2; always @(s or a) begin n = s; casex (a) 8'b1xxxxxx0: n = B; 8'bxxxx_1111: n = C; default: if (s==C) n = A; endcase end always @(posedge clk) s <= n; always @(posedge clk) case (s) A: o <= a; B: o <= o << 1; C: o <= {o[0], o[7:1]}; endcase initial begin s = 0; o = 0; end endmodule
