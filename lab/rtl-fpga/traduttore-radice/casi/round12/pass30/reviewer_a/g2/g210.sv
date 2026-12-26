module g210(input clk, input e, input [7:0] d, output [63:0] o0, output [63:0] o1, output [63:0] o2);
  localparam [5:0] T = 6'd41;
  function automatic integer fn(input integer q); fn = (q * 3) % 7; endfunction

  genvar g; generate for (g = 0; g < 2; g = g + 1) begin : B
    localparam L = g * 2 % 7;
  logic [7:2] v0;
  struct packed {logic [2:0] h; logic [5:0] p; logic [1:0] t;} v1;
  logic [1:0] v2 [6];
    always @(posedge clk) begin v0[g] <= e; end
    always @(posedge clk) begin v1.p[fn(g)] <= e; end
    always @(posedge clk) begin v2[g ^ 4] <= {e, e}; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = v1;
  assign o2[32*g +: 32] = {v2[0],v2[1],v2[2],v2[3],v2[4],v2[5]};  end endgenerate
endmodule
