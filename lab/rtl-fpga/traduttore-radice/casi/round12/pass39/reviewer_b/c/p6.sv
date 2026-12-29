module t(input logic clk, input logic [7:0] x, input logic [2:0] s, output logic [7:0] y, output logic [7:0] tr [0:7]);
 logic [7:0] w [0:15];
 for (genvar i=0;i<8;i++) assign w[8+i] = x + 8'(i*3);
 always_ff @(posedge clk) for (int i=1;i<8;i++) w[i] <= w[2*i]+w[2*i+1];
 assign w[0] = w[1]; assign y = w[s]; assign tr = w[0:7]; endmodule