module i2(input clk, input [7:0] a, input [2:0] b, output logic [7:0] y, output logic [7:0] z, output logic [7:0] w);
  logic [7:0] g;
  function automatic [7:0] f(input [7:0] x); g = g + x; f = g ^ 8'h55; endfunction
  always_ff @(posedge clk) begin int i; i = b;
    while (g[2:0] + f(8'(i)) > 8'h40 && i < 6) i = i + 1; 
    y <= i;
    for (int k = 0; k < 4 && f(1) != g + a; k++) z <= g + k;
    w <= (a[0] && f(a) > g) ? g : (g[0] | f(3)[1]) ? f(g) - g : g;
  end
endmodule
