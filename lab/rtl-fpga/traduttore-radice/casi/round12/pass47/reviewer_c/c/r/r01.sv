// a reduction network with several vector units: masked reduce of 256 lanes in a local array, with bypass of dead lanes (index of the last live lane)
module r01 #(parameter int N = 256) (input logic clk, iv, input logic signed [N-1:0][7:0] d, input logic [N-1:0] m, input logic mx, output logic signed [15:0] s, output logic signed [7:0] v, output logic [7:0] ix, output logic ov);
  typedef struct packed {logic l; logic signed [7:0] v; logic [7:0] i;} t_t; t_t t [2*N]; logic signed [15:0] a [2*N];
  always_comb begin t[0] = '0; a[0] = '0; for (int i = 0; i < N; i++) begin t[N+i] = '{l: m[i], v: d[i], i: 8'(i)}; a[N+i] = m[i] ? 16'($signed(d[i])) : '0; end
    for (int i = N-1; i > 0; i--) begin a[i] = a[2*i] + a[2*i+1]; if (!t[2*i].l) t[i] = t[2*i+1]; else if (!t[2*i+1].l) t[i] = t[2*i]; else t[i] = (mx ? t[2*i].v >= t[2*i+1].v : t[2*i].v <= t[2*i+1].v) ? t[2*i] : t[2*i+1]; end end
  always_ff @(posedge clk) begin ov <= iv; if (iv) begin s <= a[1]; v <= t[1].v; ix <= t[1].i; end end
endmodule
