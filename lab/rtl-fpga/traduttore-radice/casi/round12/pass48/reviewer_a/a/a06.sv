interface nif #(W=32, V=2)(input logic clk); logic valid; logic [W-1:0] data; logic [$clog2(V)-1:0] vc; logic [V-1:0] credit;
  modport src(input clk, credit, output valid, data, vc); modport dst(input clk, valid, data, vc, output credit, import isv);
  function automatic logic isv(int k); return valid && int'(vc) == k; endfunction
endinterface
typedef struct packed {logic [1:0] kind; logic [2:0] x, y; logic [23:0] pay;} flit_t;
module rx #(X=1, Y=1)(input logic rst, nif.dst i, output logic [4:0][31:0] o, output logic [4:0] ov, input logic [4:0] rdy);
  flit_t q [2][4]; logic [2:0] n [2]; flit_t f; logic [2:0] dir; logic s; logic [1:0] pop;
  always_comb begin pop = 0; ov = 0; o = '0; s = n[0] == 0; f = q[s][0]; 
    if (f.x > X) dir = 1; else if (f.x < X) dir = 2; else if (f.y > Y) dir = 3; else if (f.y < Y) dir = 4; else dir = 0;
    if (n[s] != 0) begin ov[dir] = 1; o[dir] = f; pop[s] = rdy[dir]; end end
  always_ff @(posedge i.clk) if (rst) begin n <= '{default: 0}; i.credit <= 0; end else begin i.credit <= pop;
    for (int v = 0; v < 2; v++) begin if (pop[v]) for (int k = 0; k < 3; k++) q[v][k] <= q[v][k+1]; if (i.isv(v)) q[v][2'(n[v] - 3'(pop[v]))] <= flit_t'(i.data); n[v] <= n[v] + 3'(i.isv(v)) - 3'(pop[v]); end end
endmodule
module tx(input logic rst, nif.src o, input logic [31:0] d, input logic v, input logic vc, output logic r);
  logic [1:0][2:0] cr; assign r = cr[vc] != 0;
  always_ff @(posedge o.clk) if (rst) begin cr <= {3'd4, 3'd4}; o.valid <= 0; end else begin o.valid <= v & r; o.data <= d; o.vc <= vc; for (int i = 0; i < 2; i++) cr[i] <= cr[i] + 3'(o.credit[i]) - 3'(v && r && vc == i); end
endmodule
module t(input logic clk, rst, input logic [31:0] d, input logic v, vc, output logic r, output logic [4:0][31:0] o, output logic [4:0] ov, input logic [4:0] rdy);
  nif l(clk); tx a(.rst, .o(l), .d, .v, .vc, .r); rx b(.rst, .i(l), .o, .ov, .rdy);
endmodule
