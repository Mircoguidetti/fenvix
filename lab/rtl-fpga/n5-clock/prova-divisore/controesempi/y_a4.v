// registro scritto da una funzione con argomento output
module q(input clk, input c, output [3:0] o0);
  reg [3:0] r = 4'd0;
  reg [3:0] t;
  function automatic void setv(output logic [3:0] o, input logic [3:0] v); o = v; endfunction
  always @(posedge clk) begin r <= t; if (c) setv(t, 4'd4); end
  assign o0 = r;
endmodule
