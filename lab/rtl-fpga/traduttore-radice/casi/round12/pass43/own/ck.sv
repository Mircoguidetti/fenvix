module k1(input [3:0] c, input [7:0] a,b, output reg [7:0] q,p,r); wire [7:0] w=a+b; wire [7:0] v=w^{8{c[1]}}; always @(posedge c[0]) q<=v; always @(negedge c[1]) p<=v+w; always @(posedge c[2] or negedge c[3]) if(!c[3]) r<=0; else r<=w|q; endmodule
module k2(input [1:0] c, input [7:0] a, output reg [7:0] q,p); wire [7:0] w=a+q; always @(posedge c[0]) q<=w; always @(posedge c[1]) p<=w^q; endmodule
module ks(input ck, input [7:0] a, output reg [7:0] q); wire [7:0] w=~a; always @(posedge ck) q<=w; endmodule
module k3(input [1:0] c, input [7:0] a, output [7:0] q,p); ks u(c[0],a,q); ks v(c[1],a^q,p); endmodule
module k4(input struct packed {logic ck; logic r;} s, input [7:0] a, output reg [7:0] q); wire [7:0] w=~a; always @(posedge s.ck or posedge s.r) if(s.r) q<=w; else q<=q+w; endmodule
