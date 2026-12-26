module g233(input clk, input e, input [7:0] d, output [95:0] o0, output [95:0] o1, output [95:0] o2);
  localparam [8:0] T = 9'd18;
  function automatic integer fn(input integer q); fn = (q * 3) % 5; endfunction

  genvar g; generate for (g = 2; g >= 0; g = g - 1) begin : B
    localparam L = g * 2 % 5;
  logic [3:0][1:0] v0;
  struct packed {logic [2:0] h; logic [3:0] p; logic [1:0] t;} v1;
  logic [1:0] v2 [4];
    always @(posedge clk) begin v0[3 - g] <= {e, e}; end
    always @(posedge clk) begin v1.p[L] <= e; end
    always @(posedge clk) begin if (e) v2[3'd4] <= {e, d[0] ^ e}; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = {v2[0],v2[1],v2[2],v2[3]};  end endgenerate
endmodule
