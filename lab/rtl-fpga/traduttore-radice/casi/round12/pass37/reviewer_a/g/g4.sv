module g4(input logic clk, rst, input logic [15:0] x, input logic v, output logic [15:0] taps [3], output logic signed [35:0] fir);
 localparam logic signed [15:0] H[8]='{-3,17,-200,900,900,-200,17,-3}; logic signed [15:0] d[8]; 
 always_ff @(posedge clk) if (rst) d<='{default:'0}; else if (v) d<='{x,d[0],d[1],d[2],d[3],d[4],d[5],d[6]};
 always_comb begin fir='0; for (int i=0;i<8;i++) fir+=36'(H[i]*d[i]); end assign taps='{d[0],d[3],d[7]};
endmodule
