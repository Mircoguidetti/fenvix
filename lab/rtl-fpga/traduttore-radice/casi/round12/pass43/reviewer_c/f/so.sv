module so (input logic clk, input logic [7:0][7:0] d, output logic [7:0][7:0] q);
 function automatic logic [7:0][7:0] bsort(input logic [7:0][7:0] x);
  logic [7:0] t;
  for (int k = 2; k <= 8; k *= 2) for (int j = k/2; j > 0; j /= 2) for (int i = 0; i < 8; i++) begin
    int l; l = i ^ j;
    if (l > i) if ((x[i] > x[l]) == ((i & k) == 0)) begin t = x[i]; x[i] = x[l]; x[l] = t; end
  end
  return x;
 endfunction
 always_ff @(posedge clk) q <= bsort(d);
endmodule
