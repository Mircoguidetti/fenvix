// quante corsie attive ci sono prima di ognuna: la somma a prefissi di un compressore di zeri (64 corsie)
module pfx64 #(parameter N=64)(input logic clk, input logic [N-1:0] v, input logic [6:0] sel, output logic [6:0] pos);
  logic [6:0] p [N];
  assign p[0] = 7'd0;
  for (genvar i=1;i<N;i++) assign p[i] = p[i-1] + 7'(v[i-1]);
  always_ff @(posedge clk) pos <= p[sel];
endmodule
