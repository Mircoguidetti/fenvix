// sorting / max-pool / topk by loops with unpacked
module h4 #(parameter int N = 64)(input logic clk, input logic signed [15:0] x [N], output logic signed [15:0] y [N], output logic [$clog2(N)-1:0] am, output logic signed [15:0] mx);
  logic signed [15:0] t [N]; logic signed [15:0] h;
  always_comb begin t = x; h = '0; for (int i=0;i<N;i++) for (int j=0;j<N-1-i;j++) if (t[j] > t[j+1]) begin h = t[j]; t[j] = t[j+1]; t[j+1] = h; end end
  always_comb begin mx = x[0]; am = 0; for (int i=1;i<N;i++) if (x[i] > mx) begin mx = x[i]; am = i[$clog2(N)-1:0]; end end
  always_ff @(posedge clk) y <= t;
endmodule
