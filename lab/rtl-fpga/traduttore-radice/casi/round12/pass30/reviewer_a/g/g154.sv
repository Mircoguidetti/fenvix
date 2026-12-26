module g154(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [14:0] T = 15'd8749;
  function automatic integer fn(input integer q); fn = (q * 3) % 5; endfunction
  logic [3:0][1:0] v0;
  logic [5:2] v1;
  logic [3:0] v2;
  genvar g; generate for (g = 0; g < 5; g = g + 1) begin : B
    localparam L = g * 2 % 5;
    always @(posedge clk) begin if (g < 3) v0[fn(g)] <= {e, d[g]}; if (g < 3) v1[-g] <= d[g]; if (e) v2[4'd3] <= d[0] ^ e; end
  end endgenerate
  assign o0 = v0;
  assign o1 = v1;
  assign o2 = v2;
endmodule
