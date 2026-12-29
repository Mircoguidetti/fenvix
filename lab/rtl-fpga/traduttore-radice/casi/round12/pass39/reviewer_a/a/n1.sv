module n1(input logic clk, a, b, input logic [1:0] i, output logic [3:0] y); logic [3:0] s; always_comb begin y = s ^ {4{b}}; s[0]=a; s[1]=b; s[2]=a^b; s[3]=0; end endmodule
module n2(input logic clk, a, b, input logic [1:0] i, output logic y); logic [3:0] s; always_comb begin y = s[i]; s[0]=a; s[1]=b; s[2]=a^b; s[3]=0; end endmodule
module n3(input logic clk, a, b, input logic [1:0] i, output logic y); logic [3:0] s; always_comb begin y = s[2]; s[0]=a; s[1]=b; end assign s[3:2]={a,b}; endmodule
module n4(input logic clk, a, b, input logic [1:0] i, output logic y); logic [3:0] s; always_comb begin y = s[1]; s[1:0]={a,b}; end assign s[3:2]={a,b}; endmodule
module n5(input logic clk, a, b, input logic [1:0] i, output logic y); struct packed {logic p; logic [2:0] q;} s; always_comb begin y = ^s.q; s.p=a; s.q={a,b,a}; end endmodule
module n6(input logic clk, a, b, input logic [1:0] i, output logic y); struct packed {logic p; logic [2:0] q;} s; always_comb begin y = 0; for (int k=0;k<3;k++) begin y ^= s.q[k]; s.q[k]= k[0]?a:b; end s.p=a; end endmodule
module n7(input logic clk, a, b, input logic [1:0] i, output logic [3:0] y); logic [3:0] s; always_ff @(posedge clk) s[0]<=a; always_comb begin y = s; s[3:1]={a,b,a}; end endmodule
module n8(input logic clk, a, b, input logic [1:0] i, output logic y); logic [3:0] s; always_ff @(posedge clk) s[0]<=a; always_comb begin y = s[i]; s[3:1]={a,b,a}; end endmodule
module n9(input logic clk, a, b, input logic [1:0] i, output logic y); logic [7:0] s [0:3]; always_ff @(posedge clk) s[0]<={8{a}}; always_comb begin y = s[i][0]; s[1]=a; s[2]=b; s[3]=0; end endmodule
