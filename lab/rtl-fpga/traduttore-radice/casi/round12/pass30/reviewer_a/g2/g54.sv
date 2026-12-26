module g54(input clk, input e, input [7:0] d, output [159:0] o0, output [159:0] o1, output [159:0] o2);
  localparam [14:0] T = 15'd23853;
  function automatic integer fn(input integer q); fn = (q * 3) % 5; endfunction

  genvar g; generate for (g = 0; g < 5; g = g + 1) begin : B
    localparam L = g * 2 % 5;
  struct packed {logic [2:0] h; logic [3:0] p; logic [1:0] t;} v0;
  logic [5:2] v1;
  logic [3:0][1:0] v2;
    always @(posedge clk) begin v0.p[$clog2(g + 3)] <= d[0] ^ e; end
    always @(posedge clk) begin if (3'd1 < 4) v1[3'd1] <= d[g]; end
    always @(posedge clk) begin v2[$clog2(g + 3)] <= {e, d[0] ^ e}; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
