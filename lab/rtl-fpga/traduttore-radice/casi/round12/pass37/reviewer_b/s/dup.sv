module big(input clk,rst,input [31:0] a,b,input [2:0] op,output logic [31:0] y,output logic z); /*verilator no_inline_module*/
 logic [31:0] r[8]; logic [2:0] p; function automatic [31:0] f(input [31:0] x,input [2:0] o); case(o) 0:f=x+1; 1:f=~x; 2:f={x[15:0],x[31:16]}; default:f=x^32'h5a; endcase endfunction
 always_ff @(posedge clk) if(rst) begin p<=0; y<=0; end else begin p<=p+op[0]; r[p]<=f(a,op)+b; y<=r[op]; end assign z=y==f(b,op); endmodule
module dup(input clk,rst,input [31:0] a,b,input [2:0] op,output [31:0] y,output [2:0] z); wire [31:0] m,n; big u0(clk,rst,a,b,op,m,z[0]); big u1(clk,rst,m,b,op,n,z[1]); big u2(clk,rst,n^m,a,~op,y,z[2]); endmodule
