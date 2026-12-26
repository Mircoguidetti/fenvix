module g295(input clk, input e, input [7:0] d, output [159:0] o0, output [159:0] o1, output [159:0] o2);
  localparam [14:0] T = 15'd9663;
  function automatic integer fn(input integer q); fn = (q * 3) % 6; endfunction

  genvar g; generate for (g = 0; g < 5; g = g + 1) begin : B
    localparam L = g * 2 % 6;
  logic [1:0] v0 [5];
  logic [1:0] v1 [5];
  struct packed {logic [2:0] h; logic [4:0] p; logic [1:0] t;} v2;
    always @(posedge clk) begin if (L + 1 < 5) v0[L + 1] <= {e, e}; end
    always @(posedge clk) begin v1[g + 0] <= {e, d[0] ^ e}; end
    always @(posedge clk) begin v2.p[L + 1] <= e; end
  assign o0[32*g +: 32] = {v0[0],v0[1],v0[2],v0[3],v0[4]};
  assign o1[32*g +: 32] = {v1[0],v1[1],v1[2],v1[3],v1[4]};
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
