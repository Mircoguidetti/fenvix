module g132(input clk, input e, input [7:0] d, output [95:0] o0, output [95:0] o1, output [95:0] o2);
  localparam [8:0] T = 9'd77;
  function automatic integer fn(input integer q); fn = (q * 3) % 7; endfunction

  genvar g; generate for (g = 0; g < 3; g = g + 1) begin : B
    localparam L = g * 2 % 7;
  logic [5:0][1:0] v0;
  logic [5:0] v1;
  struct packed {logic [2:0] h; logic [5:0] p; logic [1:0] t;} v2;
    always @(posedge clk) begin if (-g < 6) v0[-g] <= {e, d[g]}; if (g < 5) v1[4'd15 +: 2] <= {e, d[0] ^ e}; if (g < 5) v2.p[g << 1] <= d[0] ^ e; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
