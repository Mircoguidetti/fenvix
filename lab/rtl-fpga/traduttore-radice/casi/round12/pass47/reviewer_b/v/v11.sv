// verilog-95 uart with hierarchical reference, defparam, task with outputs, wor, tri bus with one hot drivers
`timescale 1ns/1ps
module v11_div(clk, rst, t); parameter D = 5; input clk, rst; output t; reg [4:0] c; assign t = c == D - 1; always @(posedge clk or posedge rst) if (rst) c <= 0; else if (t) c <= 0; else c <= c + 1; endmodule
module v11(clk, rst, rx, wr, din, tx, dout, dv, fe, busy, bus, any);
  input clk, rst, rx, wr; input [7:0] din; output tx, dv, fe, busy; output [7:0] dout, bus; output any; reg [7:0] dout; reg dv, fe, busy; reg [9:0] sh; reg [3:0] n; reg [1:0] s; reg [3:0] rn; reg [7:0] rs; reg [2:0] ph; reg act; wire t; wor any;
  v11_div u(clk, rst, t); defparam u.D = 3;
  assign tx = sh[0]; assign any = |rs; assign any = u.c[1]; assign any = busy & dv;
  task sample; input [2:0] v; output m; begin m = (v[0] & v[1]) | (v[1] & v[2]) | (v[0] & v[2]); end endtask
  reg [2:0] w; reg m;
  always @(posedge clk or posedge rst)
    if (rst) begin sh <= 10'h3ff; n <= 0; busy <= 0; end
    else if (!busy) begin if (wr) begin sh <= {1'b1, din, 1'b0}; busy <= 1; n <= 10; end end
    else if (t) begin sh <= {1'b1, sh[9:1]}; n <= n - 1; if (n == 1) busy <= 0; end
  always @(posedge clk or posedge rst)
    if (rst) begin s <= 3; w = 7; m = 1; rn <= 0; rs <= 0; ph <= 0; act <= 0; dv <= 0; fe <= 0; dout <= 0; end
    else begin s <= {s[0], rx}; dv <= 0; if (t) begin w = {w[1:0], s[1]}; sample(w, m);
      if (!act) begin if (!m) begin act <= 1; ph <= 1; rn <= 0; end end
      else if (ph == 2) begin ph <= 0; if (rn == 9) begin act <= 0; dout <= rs; dv <= m; fe <= ~m; end else begin rn <= rn + 1; rs <= {m, rs[7:1]}; end end
      else ph <= ph + 1; end end
  assign bus = act ? dout : 8'bz; assign bus = act ? 8'bz : rs;
endmodule
