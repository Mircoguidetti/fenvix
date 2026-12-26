module g28(input clk, input e, input [7:0] d, output [31:0] o0, output [31:0] o1, output [31:0] o2);
  localparam [8:0] T = 9'd145;
  function automatic integer fn(input integer q); fn = (q * 3) % 4; endfunction
  struct packed {logic [2:0] h; logic [2:0] p; logic [1:0] t;} v0;
  logic [2:0][1:0] v1;
  logic [2:0] v2;
  genvar g; generate for (g = 0; g < 3; g = g + 1) begin : B
    localparam L = g * 2 % 4;
    always @(posedge clk) begin v0.p[L] <= e; v1[L + 1] <= {e, d[g]}; v2[-g] <= d[0] ^ e; end
  end endgenerate
  assign o0 = v0;
  assign o1 = v1;
  assign o2 = v2;
endmodule
