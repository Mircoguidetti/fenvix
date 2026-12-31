//C a03 clk=2
interface axis_if #(parameter int W = 64, parameter type U = logic [3:0]) (input logic clk, rst_n);
  logic tvalid, tready, tlast; logic [W-1:0] tdata; logic [W/8-1:0] tkeep; U tuser;
  modport src(output tvalid, tdata, tkeep, tlast, tuser, input tready, clk, rst_n);
  modport dst(input tvalid, tdata, tkeep, tlast, tuser, clk, rst_n, output tready);
  function automatic logic fire(); return tvalid & tready; endfunction
endinterface
module skid #(parameter int W = 64) (axis_if.dst i, axis_if.src o);
  typedef struct packed { logic last; logic [3:0] user; logic [W/8-1:0] keep; logic [W-1:0] data; } p_t;
  p_t [1:0] q; logic [1:0] v; p_t ip; assign ip = '{last: i.tlast, user: i.tuser, keep: i.tkeep, data: i.tdata};
  assign i.tready = ~v[1]; assign o.tvalid = v[0]; assign {o.tlast, o.tuser, o.tkeep, o.tdata} = q[0];
  always_ff @(posedge i.clk or negedge i.rst_n)
    if (!i.rst_n) v <= '0;
    else begin
      if (o.tready | ~v[0]) begin
        if (v[1]) begin q[0] <= q[1]; v <= 2'b01; end else begin q[0] <= ip; v[0] <= i.tvalid; end
      end else if (i.tvalid & ~v[1]) begin q[1] <= ip; v[1] <= 1; end
    end
endmodule
module upsize #(parameter int I = 64, N = 4) (axis_if.dst i, axis_if.src o);
  logic [$clog2(N)-1:0] c; logic full;
  assign i.tready = ~full | o.tready; assign o.tvalid = full;
  always_ff @(posedge i.clk or negedge i.rst_n)
    if (!i.rst_n) begin c <= '0; full <= 0; o.tkeep <= '0; o.tlast <= 0; end
    else begin
      if (o.tready & full) begin full <= 0; o.tkeep <= '0; end
      if (i.tvalid & i.tready) begin
        o.tdata[c*I +: I] <= i.tdata; o.tkeep[c*(I/8) +: I/8] <= i.tkeep; o.tuser <= i.tuser; o.tlast <= i.tlast;
        c <= i.tlast ? '0 : c + 1'b1; if (i.tlast || c == N-1) full <= 1;
      end
    end
endmodule
module a03(input logic clk, rst_n, input logic v, l, input logic [63:0] d, input logic [7:0] k, input logic [3:0] u, output logic r, output logic ov, ol, output logic [255:0] od, output logic [31:0] ok, output logic [3:0] ou, input logic ordy, output logic [15:0] beats);
  axis_if #(64) a(clk, rst_n), b(clk, rst_n); axis_if #(256) c(clk, rst_n);
  assign a.tvalid = v, a.tdata = d, a.tkeep = k, a.tlast = l, a.tuser = u, r = a.tready;
  skid #(64) s0(.i(a), .o(b)); upsize #(64, 4) u0(.i(b), .o(c));
  assign {ov, ol, od, ok, ou} = {c.tvalid, c.tlast, c.tdata, c.tkeep, c.tuser}; assign c.tready = ordy;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) beats <= 0; else if (b.fire()) beats <= beats + 1;
endmodule
