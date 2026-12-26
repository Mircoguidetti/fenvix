module g274(input clk, input e, input [7:0] d, output [159:0] o0, output [159:0] o1, output [159:0] o2);
  localparam [14:0] T = 15'd24467;
  function automatic integer fn(input integer q); fn = (q * 3) % 5; endfunction

  genvar g; generate for (g = 0; g < 5; g = g + 1) begin : B
    localparam L = g * 2 % 5;
  logic [1:0] v0 [4];
  logic [3:0][1:0] v1;
  logic [3:0] v2;
    always @(posedge clk) begin if (g + 0 < 4) v0[g + 0] <= {e, d[0] ^ e}; if (g * 1 < 4) v1[g * 1] <= {e, d[0] ^ e}; v2[3 - g +: 2] <= {e, d[g]}; end
  assign o0[32*g +: 32] = {v0[0],v0[1],v0[2],v0[3]};
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
