// ring + tree: parametric number of nodes, arrays of interfaces in both directions, `for` with inside, localparam arrays, streaming operators, generate case
interface lnk #(parameter W = 32); logic v; logic [W-1:0] d; logic [2:0] to; logic cr; modport tx (output v, d, to, input cr); modport rx (input v, d, to, output cr); endinterface
module node #(parameter int ID = 0, W = 32) (input logic clk, rst_n, lnk.rx i, lnk.tx o, input logic lv, input logic [W-1:0] ld, input logic [2:0] lt, output logic lr, output logic ev, output logic [W-1:0] ed);
  logic mine; assign mine = i.v && i.to == 3'(ID); assign i.cr = 1; wire adv = 1; assign lr = adv & ~(i.v & ~mine);
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin o.v <= 0; o.d <= 0; o.to <= 0; ev <= 0; ed <= 0; end else begin ev <= mine; if (mine) ed <= {<<8{i.d}}; if (adv) begin o.v <= (i.v & ~mine) | lv; {o.d, o.to} <= i.v & ~mine ? {i.d, i.to} : {ld, lt}; end end
endmodule
module f08 #(parameter N = 8, W = 32) (input logic clk, rst_n, input logic [N-1:0] lv, input logic [N-1:0][W-1:0] ld, input logic [N-1:0][2:0] lt, output logic [N-1:0] lr, ev, output logic [N-1:0][W-1:0] ed, output logic [W+2:0] rsum, output logic [W-1:0] rmax);
  localparam int MAP [8] = '{0, 2, 4, 6, 7, 5, 3, 1}; lnk #(W) l [N] ();
  for (genvar k = 0; k < N; k++) begin : g node #(.ID(MAP[k]), .W(W)) n (.clk, .rst_n, .i(l[k]), .o(l[(k + 1) % N]), .lv(lv[k]), .ld(ld[k]), .lt(lt[k]), .lr(lr[k]), .ev(ev[k]), .ed(ed[k])); end
  logic [W+2:0] tr [2*N]; logic [W-1:0] mx [2*N];
  for (genvar k = 0; k < N; k++) assign tr[N+k] = ev[k] ? (W+3)'(ed[k]) : '0, mx[N+k] = ev[k] ? ed[k] : '0;
  for (genvar k = 1; k < N; k++) assign tr[k] = tr[2*k] + tr[2*k+1], mx[k] = mx[2*k] > mx[2*k+1] ? mx[2*k] : mx[2*k+1];
  assign tr[0] = '0, mx[0] = '0;
  always_ff @(posedge clk) begin rsum <= tr[1]; rmax <= mx[1]; end
endmodule
