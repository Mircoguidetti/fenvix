// interface with functions imported by a modport, static function state, task with inout, wildcard equality, repeat, disable
interface bus_if #(parameter type T = logic [7:0]) (input logic clk); T d; logic v, r; logic [3:0] cr; function automatic logic fire(); return v & r; endfunction
  modport src(output d, v, input r, import fire); modport dst(input d, v, output r, import fire); endinterface
module e01 (input logic clk, rst, input logic [7:0] a, b, input logic v, rdy, output logic [7:0] o, output logic ov, output logic [15:0] acc, output logic [3:0] pos, output logic m0, m1, output logic [7:0] pw);
  typedef struct packed {logic [2:0] tag; logic [4:0] val;} t_t; bus_if #(t_t) i0(clk), i1(clk);
  assign i0.d = a, i0.v = v;
  skid s0 (.clk, .rst, .i(i0), .o(i1)); assign o = i1.d, ov = i1.v; assign i1.r = rdy;
  task automatic upd(input logic [7:0] x, inout logic [15:0] s, output logic c); {c, s} = 17'(s) + 17'(x) * 3; endtask
  logic [15:0] t; logic c;
  always_ff @(posedge clk) begin t = acc; upd(b, t, c); if (i1.fire()) acc <= t + 16'(c); if (rst) acc <= '0; end
  always_comb begin pos = 4'd15; begin : f for (int i = 0; i < 8; i++) begin if (a[i] && !b[i]) begin pos = 4'(i); disable f; end end end end
  assign m0 = a ==? 8'b1?0?_??11, m1 = b !=? 8'bxx01_xxxx;
  always_comb begin pw = 1; repeat (b[2:0]) pw = pw * a[1:0] + 1; end
endmodule
module skid (input logic clk, rst, bus_if.dst i, bus_if.src o); logic [7:0] q; logic qv; assign i.r = ~qv; assign o.v = i.v | qv, o.d = qv ? q : i.d;
  always_ff @(posedge clk) if (rst) qv <= 0; else if (i.fire() && !o.r) begin qv <= 1; q <= i.d; end else if (o.r) qv <= 0; endmodule
