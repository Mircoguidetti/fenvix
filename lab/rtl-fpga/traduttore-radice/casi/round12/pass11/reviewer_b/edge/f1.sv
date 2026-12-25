// top=t clocks=clk=2
module pad(inout wire p, input oe, o, output i); assign p = oe ? o : 1'bz; assign i=p; endmodule
module dev(inout wire [7:0] bus, input cs, rd, input [7:0] d, input clk, output logic [7:0] cap); bufif1 b[7:0](bus, d, cs&rd); always_ff @(posedge clk) if (cs&!rd) cap<=bus; endmodule
module t(input clk, input [2:0] cs, input rd, m, input [7:0] w, input [7:0] d0,d1,d2, output [7:0] b, output logic [7:0] c0,c1,c2, output x, y, input oe, o, output scl, output [3:0] g, output [3:0] k);
 tri1 [7:0] bus; assign bus = m ? w : 8'hzz; dev u0(bus,cs[0]&!m,rd,d0,clk,c0); dev u1(bus,cs[1]&!cs[0]&!m,rd,d1,clk,c1); dev u2(bus,(cs==3'b100)&!m,rd,d2,clk,c2); assign b=bus;
 wire p; pullup(p); pad q(p,oe,o,x); tri0 r; pad s(.p(r),.oe(o),.o(oe),.i(y)); wire sc; pullup (sc); assign sc = oe ? 1'b0 : 1'bz; assign sc = o ? 1'b0 : 1'bz; assign scl=sc;
 nand n1(g[0],oe,o,m); nor n2(g[1],oe,o); xnor n3(g[2],oe,o,m); not n4(g[3],m); notif0 n5(k[0],o,oe); pulldown(k[0]); buf n6(k[1],k[2],m); assign k[3]=1'b0;
endmodule
