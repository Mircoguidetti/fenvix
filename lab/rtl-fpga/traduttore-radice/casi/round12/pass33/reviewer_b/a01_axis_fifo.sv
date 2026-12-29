package fpkg;
  typedef struct packed { logic last; logic [3:0] keep; logic [31:0] data; } beat_t;
  function automatic logic [4:0] b2g(input logic [4:0] b); return b ^ (b >> 1); endfunction
  function automatic logic [4:0] g2b(input logic [4:0] g);
    logic [4:0] b; b[4] = g[4]; for (int i = 3; i >= 0; i--) b[i] = b[i+1] ^ g[i]; return b;
  endfunction
endpackage
interface axis #(parameter W = 37)(input logic clk);
  logic valid, ready; fpkg::beat_t beat;
  modport src(output valid, beat, input ready, clk); modport dst(input valid, beat, clk, output ready);
endinterface
module afifo import fpkg::*; #(parameter D = 16, localparam A = $clog2(D))(input logic rstn_w, rstn_r, axis.dst i, axis.src o, output logic [A:0] level);
  beat_t mem [D]; logic [A:0] wb, rb, wg, rg, w1, w2, r1, r2;
  wire full = wg == {~r2[A:A-1], r2[A-2:0]}; wire empty = rg == w2;
  assign i.ready = !full; assign o.valid = !empty; assign o.beat = mem[rb[A-1:0]];
  always_ff @(posedge i.clk or negedge rstn_w) if (!rstn_w) begin wb <= '0; wg <= '0; r1 <= '0; r2 <= '0; end
    else begin {r2, r1} <= {r1, rg}; if (i.valid && i.ready) begin mem[wb[A-1:0]] <= i.beat; wb <= wb + 1'b1; wg <= b2g(wb + 1'b1); end end
  always_ff @(posedge o.clk or negedge rstn_r) if (!rstn_r) begin rb <= '0; rg <= '0; w1 <= '0; w2 <= '0; end
    else begin {w2, w1} <= {w1, wg}; if (o.valid && o.ready) begin rb <= rb + 1'b1; rg <= b2g(rb + 1'b1); end end
  assign level = wb - g2b(r2);
endmodule
module t(input logic cw, cr, rw, rr, iv, or_, input logic [36:0] d, output logic ir, ov, output logic [36:0] q, output logic [4:0] lv);
  axis a(.clk(cw)); axis b(.clk(cr));
  assign a.valid = iv; assign a.beat = d; assign ir = a.ready; assign b.ready = or_; assign ov = b.valid; assign q = b.beat;
  afifo #(.D(16)) u(.rstn_w(rw), .rstn_r(rr), .i(a), .o(b), .level(lv));
endmodule
