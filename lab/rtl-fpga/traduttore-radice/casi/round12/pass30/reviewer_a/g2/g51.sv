module g51(input clk, input e, input [7:0] d, output [95:0] o0, output [95:0] o1, output [95:0] o2);
  localparam [8:0] T = 9'd54;
  function automatic integer fn(input integer q); fn = (q * 3) % 5; endfunction

  genvar g; generate for (g = 0; g < 3; g = g + 1) begin : B
    localparam L = g * 2 % 5;
  logic [3:0] v0;
  logic [3:0][1:0] v1;
  struct packed {logic [2:0] h; logic [3:0] p; logic [1:0] t;} v2;
    always @(posedge clk) begin if ($clog2(g + 3) < 4) v0[$clog2(g + 3) +: 2] <= {e, d[g]}; end
    always @(posedge clk) begin if (3'(g * 2) < 4) v1[3'(g * 2)] <= {e, e}; end
    always @(posedge clk) begin if (e) v2.p[3'(g * 2)] <= d[0] ^ e; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
