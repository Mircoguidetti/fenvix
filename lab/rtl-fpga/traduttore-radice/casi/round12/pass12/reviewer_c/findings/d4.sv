module d4(input clk, input [7:0] a, b, output logic [7:0] y);
  logic [7:0] n; 
  always_ff @(posedge clk) begin 
    n = a; if (b[0]) n = b;  y <= n / n;
  end
endmodule
