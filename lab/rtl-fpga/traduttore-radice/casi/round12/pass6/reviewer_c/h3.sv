module h3(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] m[2]; logic [1:0] p;
  function automatic [1:0] nx(); p = p + 1; nx = p; endfunction
  always_ff @(posedge clk) begin m[nx()[0]] <= a + p; if (nx() == 1 || b[0]) y <= p; z <= {nx(), p, nx(), p}; end
endmodule
