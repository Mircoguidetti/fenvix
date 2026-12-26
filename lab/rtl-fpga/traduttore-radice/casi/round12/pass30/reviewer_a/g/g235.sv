module g235(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [5:0] T = 6'd23;
  function automatic integer fn(input integer q); fn = (q * 3) % 6; endfunction
  logic [4:0] v0;
  logic [4:0] v1;
  logic [4:0][1:0] v2;
  genvar g; generate for (g = 1; g >= 0; g = g - 1) begin : B
    localparam L = g * 2 % 6;
    always @(posedge clk) begin if (e) v0[g * 1 +: 2] <= {e, d[g]}; end
    always @(posedge clk) begin if (1 - g < 5) v1[1 - g +: 2] <= {e, d[g]}; end
    always @(posedge clk) begin v2[4 - g] <= {e, e}; end
  end endgenerate
  assign o0 = v0;
  assign o1 = v1;
  assign o2 = v2;
endmodule
