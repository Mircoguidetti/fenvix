module x2(input clk,input signed [32:0] a,input signed [6:0] b,input [2:0] e,input signed [2:0] se,output logic signed [40:0] y,output logic signed [33:0] z,output logic [15:0] p1,output logic signed [15:0] p2,output logic signed [7:0] d1,d2,output logic [64:0] c);
 always_ff @(posedge clk) begin y<=a*b-(a>>>b[2:0]); z<=-a+b; p1<=2**e; p2<=(-2)**e; d1<=b/3; d2<=b%-4; c<={a,a[31:0]}+65'(b); end
endmodule
