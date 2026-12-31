module t(input clk, rst_n, input [3:0] a, output logic [3:0] y, output logic o);
 typedef enum logic [1:0] {I,R,D='b11} s_t; s_t s, n; logic [3:0] c;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin s<=I; c<='0; end else begin s<=n; if (s==R) c<=c+1; else if (n==R) c<='0; end
 always_comb begin n=s; o=0; unique case (s) I: if (a[0]) n=R; R: begin o=1; if (c==a) n=D; end D: n=I; endcase end
 assign y = c;
endmodule
