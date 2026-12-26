module g237(input clk, input e, input [7:0] d, output [159:0] o0, output [159:0] o1, output [159:0] o2);
  localparam [14:0] T = 15'd7449;
  function automatic integer fn(input integer q); fn = (q * 3) % 9; endfunction

  genvar g; generate for (g = 0; g < 5; g = g + 1) begin : B
    localparam L = g * 2 % 9;
  logic [7:0] v0;
  logic [1:0] v1 [8];
  logic [9:2] v2;
    always @(posedge clk) begin if (g < 7) v0[7 - g +: 2] <= {e, d[g]}; v1[7 - g] <= {e, d[0] ^ e}; if (-g < 8) v2[-g] <= e; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = {v1[0],v1[1],v1[2],v1[3],v1[4],v1[5],v1[6],v1[7]};
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
