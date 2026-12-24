module i1(input clk, input [7:0] a, input [7:0] b, output logic [15:0] y, output logic [7:0] z, output logic [7:0] w, output logic [7:0] v);
  typedef struct packed { logic [7:0] h; logic [7:0] l; } s; logic [7:0] g; s q; logic [7:0] m[4];
  function automatic [7:0] f(input [7:0] x); g = g + x; f = g ^ 8'h55; endfunction
  always_ff @(posedge clk) begin
    q <= '{h: g + f(a), l: g ^ f(b)};
    if (g > f(b)) z <= g - f(a); 
    case (g ^ f(a)) 8'h55: w <= 1; 8'h54: w <= g; default: w <= g ^ f(1); endcase
    m[g[1:0] + f(b)] <= g;
    v <= {g[3:0], 4'(f(a))} ^ {2{4'(f(2)) ^ g[7:4]}};
  end
  assign y = q ^ {m[0], m[a[1:0]]};
endmodule
