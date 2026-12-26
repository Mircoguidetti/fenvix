module g247(input clk, input e, input [7:0] d, output [127:0] o0, output [127:0] o1, output [127:0] o2);
  localparam [11:0] T = 12'd4085;
  function automatic integer fn(input integer q); fn = (q * 3) % 7; endfunction

  genvar g; generate for (g = 3; g >= 0; g = g - 1) begin : B
    localparam L = g * 2 % 7;
  logic [5:0] v0;
  logic [1:0] v1 [6];
  logic [7:2] v2;
    always @(posedge clk) begin v0[3'(g * 2)] <= d[0] ^ e; if (g < 5) v1[5 - g] <= {e, e}; if (e) v2[-g] <= d[g]; end
  assign o0[32*g +: 32] = v0;
  assign o1[32*g +: 32] = {v1[0],v1[1],v1[2],v1[3],v1[4],v1[5]};
  assign o2[32*g +: 32] = v2;  end endgenerate
endmodule
