module w123(input logic clk, input logic [7:0] a,b,c, input logic [4:0] i, input logic [1:0] j, output logic [31:0] ov, output logic [31:0] om, output logic [23:0] os, output logic [71:0] op);
 typedef struct packed {logic [7:0] x,y,z;} t; logic [31:0] v; logic [7:0] m[0:3]; t s; t p[0:2];
 function automatic logic [15:0] f(input logic [15:0] q, input logic [7:0] w); logic [15:0] u; u=q; u[7:4]=w[3:0]; if(w[7]) return u+1; u[15]=^w; return u; endfunction
 task automatic g(input logic [15:0] q, inout logic [7:0] w); w[3:0]=q[7:4]; w=w+q[7:0]; endtask
 initial begin v=0; s=0; for(int k=0;k<4;k++) m[k]=0; for(int k=0;k<3;k++) p[k]=0; end
 always_ff @(posedge clk) begin if(s < 137) begin s.z = (a[0] ? (m[3][5:4] | 92) : s.y[j%8]); end else begin if(b[5]) begin g((c[7] ? {m[0],m[1]} : a), s); p[1].y = s.x[i[2:0]]; v[24:13] = s; end else begin s.z = ((s | s) | f({m[0],m[1]},{m[3],m[2],m[1]})); end end v[24:11] = p[1]; s.x = v[21]; s = ((c & a) ^ (i==7 ? v : 13)); v[29:7] = (~s); s = p[1]; m[j%4][5:1] = (f(c,b) & (a + m[2])); s.z = f(({m[3],m[2],m[1]} & a),f(b,c)); s = s; ov<=v; end
 assign om={m[3],m[2],m[1],m[0]}; assign os=s; assign op={p[2],p[1],p[0]};
endmodule
