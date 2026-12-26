module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic logic [7:0] sum(logic [7:0] m[4]); sum=0; foreach(m[k]) sum+=m[k]; endfunction logic [7:0] m[4]; always_comb begin m[0]=a;m[1]=b;m[2]=sa;m[3]=i; end assign y=sum(m); assign r=8'(a+b+sa+i);

endmodule
