module g281(input clk, input e, input [7:0] d, output [127:0] o0, output [127:0] o1, output [127:0] o2);
  localparam [11:0] T = 12'd2019;
  function automatic integer fn(input integer q); fn = (q * 3) % 4; endfunction

  genvar g; generate for (g = 3; g >= 0; g = g - 1) begin : B
    localparam L = g * 2 % 4;
  logic [1:0] v0 [3];
  logic [2:0] v1;
  struct packed {logic [2:0] h; logic [2:0] p; logic [1:0] t;} v2;
    always @(posedge clk) begin if (e) v0[2 - g] <= {e, d[g]}; end
    always @(posedge clk) begin if (e) v1[-g] <= e; end
    always @(posedge clk) begin if (g < 2) v2.p[3'd1] <= e; end
  assign o0[32*g +: 32] = {v0[0],v0[1],v0[2]};
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
