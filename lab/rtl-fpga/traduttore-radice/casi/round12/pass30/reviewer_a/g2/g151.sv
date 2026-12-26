module g151(input clk, input e, input [7:0] d, output [95:0] o0, output [95:0] o1, output [95:0] o2);
  localparam [8:0] T = 9'd154;
  function automatic integer fn(input integer q); fn = (q * 3) % 7; endfunction

  genvar g; generate for (g = 0; g < 3; g = g + 1) begin : B
    localparam L = g * 2 % 7;
  logic [1:0] v0 [6];
  logic [5:0][1:0] v1;
  logic [5:0] v2;
    always @(posedge clk) begin v0[-g] <= {e, d[0] ^ e}; if (g < 6) v1[g] <= {e, e}; if (e) v2[3'd0 +: 2] <= {e, e}; end
  assign o0[32*g +: 32] = {v0[0],v0[1],v0[2],v0[3],v0[4],v0[5]};
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
