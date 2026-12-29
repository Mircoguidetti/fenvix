typedef struct packed {logic last; logic [2:0] id; logic [7:0] data;} flit_t;
interface lk(input logic clk); flit_t f; logic v; logic cr; modport m(output f,v, input cr); modport s(input f,v, output cr); endinterface
module tx(lk.m l, input logic clk, rst, input flit_t d, input logic v, output logic rdy); logic [2:0] c; assign rdy = c!=0; assign l.f=d; assign l.v = v&rdy;
 always_ff @(posedge clk) if (rst) c<=4; else c <= c - 3'(l.v) + 3'(l.cr); endmodule
module rx(lk.s l, input logic clk, rst, input logic pop, output flit_t q, output logic qv); flit_t b[4]; logic [2:0] w,r; assign qv = w!=r; assign q=b[r[1:0]];
 always_ff @(posedge clk) if (rst) begin w<=0;r<=0;l.cr<=0; end else begin l.cr <= pop&qv; if (l.v) begin b[w[1:0]]<=l.f; w<=w+1; end if (pop&qv) r<=r+1; end endmodule
module t(input logic clk, rst, input flit_t d, input logic v, pop, output logic rdy, output flit_t q, output logic qv); lk l(clk); tx a(l,clk,rst,d,v,rdy); rx b(l,clk,rst,pop,q,qv); endmodule
