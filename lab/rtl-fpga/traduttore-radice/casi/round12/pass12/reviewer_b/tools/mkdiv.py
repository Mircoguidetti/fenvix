import sys
N,D,W=map(int,sys.argv[1:4]); name=sys.argv[4]
print(f"""// {N} channels: numerator and denominator go through {D} registers each, then they are divided
module {name}(input clk, rst, input [{W-1}:0] x, y, input [{max(1,(N-1).bit_length())-1}:0] sel, output reg [{W-1}:0] q);
  reg [{W-1}:0] n [0:{N-1}][0:{D-1}], d [0:{N-1}][0:{D-1}]; reg [{W-1}:0] r [0:{N-1}];
  genvar i; integer k;
  generate for (i = 0; i < {N}; i = i + 1) begin : ch
    integer j;
    always @(posedge clk) begin
      n[i][0] <= (i == 0) ? x : n[(i+{N}-1)%{N}][{D-1}] + x; d[i][0] <= (i == 0) ? y : d[(i+{N}-1)%{N}][{D-1}] ^ y;
      for (j = 1; j < {D}; j = j + 1) begin n[i][j] <= n[i][j-1]; d[i][j] <= d[i][j-1]; end
      r[i] <= n[i][{D-1}] / d[i][{D-1}];
    end
  end endgenerate
  always @(posedge clk) q <= r[sel];
endmodule""")
