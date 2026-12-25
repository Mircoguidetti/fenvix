// top=t clocks=clk=2
module t(input clk, rst_n, input [3:0] a, b, input [1:0] m, input [31:0] w, output logic [7:0] q, output logic [31:0] z, output logic o1, o2, output logic [3:0] g);
 // blocking temp + functions with outputs + inout tasks
 typedef enum logic [1:0] {A,B,C,D} e; e s, n;
 task automatic step(input e c, input logic x, output e nx, inout logic [7:0] acc); nx=c; case(c) A: if (x) nx=B; B: begin acc=acc+1; nx=C; end C: nx = x?D:A; D: begin acc=acc<<1; nx=A; end endcase endtask
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin s<=A; q<=1; end else begin logic [7:0] t; e x; t=q; step(s, a[0], x, t); if (b[0]) step(x, a[1], x, t); s<=x; q<=t; end
 function automatic void split(input [31:0] v, output logic [15:0] h, l); h=v[31:16]; l=v[15:0]; endfunction
 always_comb begin logic [15:0] h,l; split(w,h,l); z={l,h}; for (int i=0;i<4;i++) begin if (a[i]) continue; if (b[i]) break; z[8*i+:8]=~z[8*i+:8]; end end
 always_comb unique0 case (1'b1) a[0]: o1=b[0]; a[1]: o1=b[1]; default: o1=0; endcase
 always_comb priority if (a>b) o2=1; else if (a==b) o2=m[0]; else o2=0;
 generate genvar i; for (i=0;i<4;i=i+1) begin : x if (i==0) assign g[i]=a[i]; else begin : y wire p=x[i-1].k; assign g[i]=p^a[i]; end wire k=g[i]&b[i]; end endgenerate
endmodule
