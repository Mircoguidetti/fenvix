module w128(input logic clk, input logic [7:0] a,b,c, input logic [4:0] i, input logic [1:0] j, output logic [31:0] ov, output logic [31:0] om, output logic [23:0] os, output logic [71:0] op);
 typedef struct packed {logic [7:0] x,y,z;} t; logic [31:0] v; logic [7:0] m[0:3]; t s; t p[0:2];
 function automatic logic [15:0] f(input logic [15:0] q, input logic [7:0] w); logic [15:0] u; u=q; u[7:4]=w[3:0]; if(w[7]) return u+1; u[15]=^w; return u; endfunction
 task automatic g(input logic [15:0] q, inout logic [7:0] w); w[3:0]=q[7:4]; w=w+q[7:0]; endtask
 always_comb begin v={a,b,c,a}; m[0]=a; m[1]=b; m[2]=c; m[3]=a^b; s={b,a,c}; p[0]=s; p[1]=24'(v); p[2]={c,c,a}; s.x = ({s.z[4],m[j%4][5:0]} ^ f({m[0],m[1]},p[0])); s.y = (~m[1]); v[j%4*8+:8] = ((v[1*8+:8] | {m[3],m[2],m[1]}) + (~s.y[j%8])); v[22:15] = (i==2 ? (i==5 ? {m[0],m[1]} : 110) : (a ^ {m[0],m[1]})); v[i[1:0]*8+:8] = p[1].y; p[2].y = f(p[1],(s - s)); s = f((p[1].y | c),{m[0],m[1]}); p[1].y = f((v + s),({m[3],m[2],m[1]} - s.y[i[2:0]])); m[2][3:1] = f((i==7 ? c : s),(v[4] ^ b)); v = v[i[1:0]*8+:8]; p[i[1:0]].x = {p[1],v}; ov=v; end
 assign om={m[3],m[2],m[1],m[0]}; assign os=s; assign op={p[2],p[1],p[0]};
endmodule
