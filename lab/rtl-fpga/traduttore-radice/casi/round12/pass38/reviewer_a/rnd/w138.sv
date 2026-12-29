module w138(input logic clk, input logic [7:0] a,b,c, input logic [4:0] i, input logic [1:0] j, output logic [31:0] ov, output logic [31:0] om, output logic [23:0] os, output logic [71:0] op);
 typedef struct packed {logic [7:0] x,y,z;} t; logic [31:0] v; logic [7:0] m[0:3]; t s; t p[0:2];
 function automatic logic [15:0] f(input logic [15:0] q, input logic [7:0] w); logic [15:0] u; u=q; u[7:4]=w[3:0]; if(w[7]) return u+1; u[15]=^w; return u; endfunction
 task automatic g(input logic [15:0] q, inout logic [7:0] w); w[3:0]=q[7:4]; w=w+q[7:0]; endtask
 initial begin v=0; s=0; for(int k=0;k<4;k++) m[k]=0; for(int k=0;k<3;k++) p[k]=0; end
 always_ff @(posedge clk) begin for(int k=0;k<3;k++) begin v[15] = v; m[3'(k%4)][6:5] = (({m[0],m[1]} | b) | (~m[3'(k%4)][3:2])); end p[i[1:0]].y = p[1]; m[i[1:0]] = ((~s) | p[2].x); m[3] = ((~v[3*8+:8]) + (i==3 ? b : {m[0],m[1]})); if(j!=1) begin s.z[1] = a; end else begin p[0] = (~m[i[1:0]][1:1]); end v[j%32] = (~s.z); for(int k=0;k<4;k++) begin s.x[j%8] = (j!=3 ? a : v); m[0] = {m[0],m[1]}; end v[20] = s; s.y[0] = {v[11:8],v[26:6]}; v[15:10] = f((~s),({m[3],m[2],m[1]} - b)); s.x = (~s.y[2]); v[2] = b; s.z = (~v); p[i[1:0]] = {p[2],s}; if(b[1]) begin s.y[j%8] = (~p[1]); g((b ^ b), m[1]); end else begin v[24] = (~s.y); p[i[1:0]] = f(218,v); end ov<=v; end
 assign om={m[3],m[2],m[1],m[0]}; assign os=s; assign op={p[2],p[1],p[0]};
endmodule
