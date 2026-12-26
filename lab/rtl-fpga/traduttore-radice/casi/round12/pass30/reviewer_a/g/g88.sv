module g88(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [8:0] T = 9'd505;
  function automatic integer fn(input integer q); fn = (q * 3) % 7; endfunction
  logic [1:0] v0 [6];
  logic [5:0] v1;
  logic [1:0] v2 [6];
  genvar g; generate for (g = 0; g < 3; g = g + 1) begin : B
    localparam L = g * 2 % 7;
    always @(posedge clk) begin v0[g] <= {e, d[g]}; v1[fn(g)] <= e; v2[-g] <= {e, d[g]}; end
  end endgenerate
  assign o0 = {v0[0],v0[1],v0[2],v0[3],v0[4],v0[5]};
  assign o1 = v1;
  assign o2 = {v2[0],v2[1],v2[2],v2[3],v2[4],v2[5]};
endmodule
