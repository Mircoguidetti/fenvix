package p; typedef enum logic [1:0] {IDLE, RUN, DONE} st_t; typedef struct packed { logic [3:0] id; logic [2:0][7:0] b; st_t s; } pkt_t;
 function automatic logic [7:0] sat(input logic signed [9:0] x); return x > 127 ? 8'd127 : x < -128 ? 8'h80 : x[7:0]; endfunction endpackage
interface bus_if #(parameter W=8)(input logic clk); logic v, r; logic [W-1:0] d; modport m(output v, d, input r); modport s(input v, d, output r); endinterface
module prod import p::*; #(parameter N=3)(input logic clk, rst_n, input logic [7:0] x, bus_if.m o);
  logic [$clog2(N+1)-1:0] c;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin c <= '0; o.v <= 0; o.d <= '0; end
    else if (!o.v || o.r) begin c <= c == N ? '0 : c + 1'b1; o.v <= ^x; o.d <= x + c; end
endmodule
module cons import p::*; (input logic clk, rst_n, bus_if.s i, output pkt_t k, output logic signed [7:0] acc);
  st_t s, n; pkt_t q; logic signed [9:0] sum;
  assign i.r = s != DONE; assign k = q; assign sum = $signed(acc) + $signed(i.d);
  always_comb begin n = s; unique case (s) IDLE: if (i.v) n = RUN; RUN: if (i.d[0]) n = DONE; DONE: n = IDLE; default: n = IDLE; endcase end
  always_ff @(posedge clk, negedge rst_n) if (~rst_n) begin s <= IDLE; q <= '0; acc <= 0; end
    else begin s <= n; if (i.v & i.r) begin q.b <= {q.b[1:0], i.d}; q.id++; q.s <= n; acc <= sat(sum); end end
endmodule
module e01(input logic clk, rst_n, input logic [1:0][7:0] x, output p::pkt_t k [2], output logic signed [7:0] a [2]);
  for (genvar g = 0; g < 2; g++) begin : l bus_if #(8) b(.clk); prod #(.N(3+g)) u(.clk, .rst_n, .x(x[g]), .o(b)); cons c(.clk, .rst_n, .i(b), .k(k[g]), .acc(a[g])); end
endmodule
