module g142(input clk, input e, input [7:0] d, output [159:0] o0, output [159:0] o1, output [159:0] o2);
  localparam [14:0] T = 15'd23540;
  function automatic integer fn(input integer q); fn = (q * 3) % 9; endfunction

  genvar g; generate for (g = 0; g < 5; g = g + 1) begin : B
    localparam L = g * 2 % 9;
  logic [7:0] v0;
  struct packed {logic [2:0] h; logic [7:0] p; logic [1:0] t;} v1;
  struct packed {logic [2:0] h; logic [7:0] p; logic [1:0] t;} v2;
    always @(posedge clk) begin v0[g ^ 4 +: 2] <= {e, d[0] ^ e}; if (4 - g < 8) v1.p[4 - g] <= e; if (e) v2.p[g + 0] <= d[0] ^ e; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
