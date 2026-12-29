// line buffer + ping-pong bank with struct words and byte enables, read-modify-write
typedef struct packed {logic [2:0] tag; logic signed [12:0] v;} w_t;
module ls1(input clk,rst,input sw,we,input [1:0] be,input [2:0] wa,ra,input w_t d,input rmw,output w_t q,output w_t q2,output logic bank,output logic signed [15:0] acc);
  w_t m[2][8]; 
  always_ff @(posedge clk) if(rst) bank<=0; else if(sw) bank<=~bank;
  always_ff @(posedge clk) begin
    if(we) begin if(be[0]) m[bank][wa][7:0]<=d[7:0]; if(be[1]) m[bank][wa][15:8]<=d[15:8]; end
    else if(rmw) m[bank][wa].v <= m[bank][wa].v + d.v;
    q<=m[!bank][ra]; end
  assign q2=m[bank][wa];
  always_ff @(posedge clk) if(rst) acc<=0; else acc <= acc + m[~bank][ra].v;
endmodule
