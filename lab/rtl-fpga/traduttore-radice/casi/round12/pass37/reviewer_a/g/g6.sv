module g6(input logic clk,rst_n, input logic req, input logic [1:0] n, output logic ack, output logic [3:0] st, input logic hold);
 typedef enum logic [3:0] {S0=4'b0001,S1=4'b0010,S2=4'b0100,S3=4'b1000} s_t; s_t s,sn; logic [1:0] c;
 always_ff @(posedge clk, negedge rst_n) if(~rst_n) {s,c}<={S0,2'd0}; else if(!hold) begin s<=sn; if (s==S1) c<=c-1; else c<=n; end
 always_comb begin sn=s; ack=1'b0; unique case (1'b1) s[0]: if (req) sn=n==0?S2:S1; s[1]: if (c==1) sn=S2; s[2]: begin ack=1; sn=S3; end s[3]: if (!req) sn=s.next(); endcase end assign st=s;
endmodule
