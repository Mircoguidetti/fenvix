module g32(input clk, input e, input [7:0] d, output [95:0] o0, output [95:0] o1, output [95:0] o2);
  localparam [8:0] T = 9'd19;
  function automatic integer fn(input integer q); fn = (q * 3) % 4; endfunction

  genvar g; generate for (g = 0; g < 3; g = g + 1) begin : B
    localparam L = g * 2 % 4;
  logic [2:0] v0;
  logic [2:0] v1;
  logic [1:0] v2 [3];
    always @(posedge clk) begin if (3'd1 < 3) v0[3'd1 +: 2] <= {e, d[0] ^ e}; end
    always @(posedge clk) begin v1[3 - 1 - L] <= e; end
    always @(posedge clk) begin if (e) v2[3'(g * 2)] <= {e, d[g]}; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = {v2[0],v2[1],v2[2]};  end endgenerate
endmodule
