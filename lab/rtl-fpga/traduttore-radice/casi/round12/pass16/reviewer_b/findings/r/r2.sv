package bus_pkg;
  typedef enum logic [1:0] {OKAY = 2'b00, SLVERR = 2'b10, DECERR = 2'b11} resp_e;
  typedef struct packed { logic [7:0] addr; logic [31:0] data; logic [3:0] strb; logic valid; } req_t;
  typedef struct packed { logic [31:0] data; resp_e resp; logic ready; } rsp_t;
  function automatic logic [31:0] merge(input logic [31:0] o, n, input logic [3:0] s); for (int i = 0; i < 4; i++) merge[8*i +: 8] = s[i] ? n[8*i +: 8] : o[8*i +: 8]; endfunction
endpackage
interface bus_if (input logic clk, rst_n); import bus_pkg::*; req_t req; rsp_t rsp; modport m (output req, input rsp, clk, rst_n); modport s (input req, clk, rst_n, output rsp); endinterface
module regs import bus_pkg::*; #(parameter logic [7:0] BASE = 0, parameter int N = 4) (bus_if.s b, output logic [N-1:0][31:0] q);
  logic sel; logic [$clog2(N)-1:0] ix; assign sel = b.req.valid && b.req.addr >= BASE && b.req.addr < BASE + 4*N; assign ix = b.req.addr[2 +: $clog2(N)];
  always_ff @(posedge b.clk, negedge b.rst_n) if (!b.rst_n) begin for (int i = 0; i < N; i++) q[i] <= 32'(i) * 32'h1111; b.rsp <= '{default: '0, resp: OKAY}; end
    else begin b.rsp.ready <= sel; b.rsp.resp <= sel ? OKAY : DECERR; b.rsp.data <= q[ix]; if (sel && |b.req.strb) q[ix] <= merge(q[ix], b.req.data, b.req.strb); end
endmodule
module bus_top import bus_pkg::*; (input logic clk, rst_n, input logic [7:0] addr, input logic [31:0] data, input logic [3:0] strb, input logic v, output logic [31:0] o, output logic [1:0] r, output logic rdy, output logic [31:0] x);
  bus_if bs [2] (.clk, .rst_n); logic [1:0][3:0][31:0] q;
  for (genvar g = 0; g < 2; g++) begin : sl always_comb begin bs[g].req = '{addr: addr, data: data, strb: strb, valid: v & (addr[4] == g)}; end regs #(.BASE(8'(16*g)), .N(4)) u (.b(bs[g]), .q(q[g])); end
  always_comb begin unique case (1'b1) bs[0].rsp.ready: begin o = bs[0].rsp.data; r = bs[0].rsp.resp; end bs[1].rsp.ready: begin o = bs[1].rsp.data; r = bs[1].rsp.resp; end default: begin o = '0; r = DECERR; end endcase rdy = bs[0].rsp.ready | bs[1].rsp.ready; end
  always_comb begin x = '0; foreach (q[i, j]) x ^= q[i][j]; end
endmodule
