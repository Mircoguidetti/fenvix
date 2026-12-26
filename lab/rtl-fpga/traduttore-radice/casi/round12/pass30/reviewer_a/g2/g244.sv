module g244(input clk, input e, input [7:0] d, output [159:0] o0, output [159:0] o1, output [159:0] o2);
  localparam [14:0] T = 15'd16526;
  function automatic integer fn(input integer q); fn = (q * 3) % 7; endfunction

  genvar g; generate for (g = 0; g < 5; g = g + 1) begin : B
    localparam L = g * 2 % 7;
  struct packed {logic [2:0] h; logic [5:0] p; logic [1:0] t;} v0;
  logic [5:0] v1;
  logic [5:0][1:0] v2;
    always @(posedge clk) begin if (g < 5) v0.p[T[g*3 +: 3]] <= d[0] ^ e; end
    always @(posedge clk) begin if ($clog2(g + 3) < 6) v1[$clog2(g + 3) +: 2] <= {e, d[g]}; end
    always @(posedge clk) begin if (g < 5) v2[4'd12] <= {e, d[g]}; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
