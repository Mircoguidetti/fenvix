// decode with a default assignment missing on impossible values, enum with 5 of 8 values
module b1(input clk, input rst, input [3:0] op, input [7:0] a,b, output logic [7:0] y, output logic f, output logic [2:0] st);
 typedef enum logic [2:0] {S0,S1,S2,S3,S4} s_t; s_t s,n; logic [7:0] t; 
 always_comb begin n=s; t='0; unique case(s) S0: if(op[0]) n=S1; S1: begin n=S2; t=a; end S2: begin t=b; if(op[1]) n=S3; else n=S0; end S3: begin n=S4; t=a&b; end S4: n=S0; default: n=S0; endcase f = n!=s; if(f) t^=8'h01; end
 always_ff @(posedge clk) if(rst) s<=S0; else s<=n; assign y=t; assign st=s; endmodule
