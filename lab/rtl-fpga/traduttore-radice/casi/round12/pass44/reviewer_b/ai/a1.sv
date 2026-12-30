module a1 #(parameter N=8)(input clk, rst_n, input [N-1:0] mask, input [N-1:0][7:0] din, input vin, output logic [N-1:0][7:0] dout, output logic [$clog2(N):0] cnt, output logic vout);
 // sparse compress
 logic [N-1:0][7:0] c; logic [$clog2(N):0] k;
 always_comb begin c = '0; k = '0; for (int i=0;i<N;i++) if (mask[i]) begin c[k[$clog2(N)-1:0]] = din[i]; k = k + 1'b1; end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin dout<='0; cnt<='0; vout<='0; end else begin vout<=vin; if (vin) begin dout<=c; cnt<=k; end end
endmodule
