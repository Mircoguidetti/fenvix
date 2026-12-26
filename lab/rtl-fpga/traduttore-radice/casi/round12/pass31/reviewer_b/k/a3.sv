module a3(input clk, input rst, input [3:0] a, input signed [3:0] b, input [1:0] m, output logic [7:0] y, output logic signed [7:0] z, output logic [5:0] w, output logic lt);
 typedef enum logic signed [2:0] {N2=-2,N1=-1,Z0=0,P1=1} e_t; e_t s;
 always_ff @(posedge clk) if(rst) s<=Z0; else case(s) N2: s<=m[0]?N1:N2; N1: s<=Z0; Z0: s<= m[1]?P1:N2; P1: if(b<s) s<=N2; default: s<=Z0; endcase
 assign z = b*s; assign y = {4{s[1:0]}}^{a,b}; assign w = 6'(s)+6'(b); assign lt = b < s;
endmodule
