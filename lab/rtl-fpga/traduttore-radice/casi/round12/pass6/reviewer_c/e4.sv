module e4(input clk, input [7:0] a, input [2:0] b, output reg [7:0] y, output reg [7:0] z);
  function automatic [7:0] f(input [7:0] x); if (x[0]) return x+1; else f = x ^ 8'h55; endfunction
  function automatic [7:0] h(input [7:0] x); h = 0; for (int i=0;i<8;i++) if (x[i]) h = h + 1; endfunction
  always_comb begin int i; i=0;
    y = a[7] ? f(a) + h(b) : h(f(a));
    z = 0;
    while (i < 8 && z < 5) begin if (a[i]) z++; i++; end
  end
endmodule
