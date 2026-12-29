interface bus #(W=8)(input clk); logic [W-1:0] d; logic v; function automatic logic par(); return ^d; endfunction modport m(input clk,output d,v,import par); modport s(input clk,d,v,import par); endinterface
module src(bus.m b,input [7:0] x,input e); always_ff @(posedge b.clk) begin b.d<=x; b.v<=e; end endmodule
module dst(bus.s b,output logic [7:0] y,output p); always_ff @(posedge b.clk) if(b.v) y<=b.d; assign p=b.par(); endmodule
module q3(input clk,input [3:0][7:0] x,input [3:0] e,output [3:0][7:0] y,output [3:0] p,output [7:0] h);
 bus b[4](clk); src s[4](b,x,e); dst d[4](b,y,p); assign h=q3.d[2].y^b[1].d;
endmodule
