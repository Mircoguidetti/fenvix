// interface with modports + functions + params; multiple clocks domain each sync ram; clock enable through and
interface ram_if #(A=4,D=8)(input logic clk); logic en,we; logic [A-1:0] a; logic [D-1:0] d,q; modport slv(input clk,en,we,a,d,output q); modport mst(input clk,q,output en,we,a,d); endinterface
module ram #(A=4,D=8)(ram_if.slv p); logic [D-1:0] m[2**A]; always_ff @(posedge p.clk) if(p.en) begin if(p.we) m[p.a]<=p.d; p.q<=p.we?p.d:m[p.a]; end endmodule
module h3(input clk,rst,input [7:0] d,input [3:0] a,input e,w,output logic [15:0] q,output logic [3:0] c);
 ram_if #(4,16) i(.clk(clk)); ram_if j(clk); ram #(4,16) r1(i); ram r2(j.slv); assign i.en=e; assign i.we=w; assign i.a=a; assign i.d={d,~d}; assign j.en=1'b1; assign j.we=q[0]; assign j.a=c; assign j.d=i.q[11:4];
 always_ff @(posedge clk) if(rst) begin c<=0; q<=0; end else begin c<=c+j.q[1:0]; q<=i.q+{j.q,j.q}; end
endmodule
