module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
typedef enum logic [2:0] {I,L,S,D} st; st s,n; logic [3:0] c; always_comb begin n=s; unique case(s) I: if(a[0]) n=L; L: n=S; S: if(c==0) n=D; D: n=I; default: n=I; endcase end always_ff @(posedge clk or posedge rst) if(rst) begin s<=I;c<=0; end else begin s<=n; if(s==L) c<=b[3:0]; else if(s==S) c<=c-1; end
int z; logic [3:0] e; always_ff @(posedge clk or posedge rst) if (rst) begin z<=0; e<=0; end else begin case(z) 0: z<= a[0]?1:0; 1: begin z<=2; e<=b[3:0]; end 2: begin if (e==0) z<=3; e<=e-1; end 3: z<=0; endcase end assign y={s,c}; assign r={z[2:0],e};

endmodule
