module c620000092(input clk, rn, e, input [11:0] a, b, output [11:0] oq0, output [11:0] oq1, output [11:0] oq2, output [11:0] oq3);
 logic [11:0] q0; initial q0 <= 12'd608; always_ff @(posedge clk) begin  begin automatic int j; j=0; while (j<100) begin q0[j%12] <= a[j%12] ^ q0[j%12]; j=j+1; end end end
 logic [11:0] q1;  always_ff @(posedge clk) begin  begin automatic int j; j=0; do begin q1[j%12] = q1[(j+1)%12]; j++; end while (j<5); end end
 logic [11:0] q2; always_ff @(posedge clk) unique casez (a[4:0]) 5'b111??: q2 <= 12'd578; 5'b?0???: q2 <= (a+b); 5'b?1101: q2 <= (a+b); default: q2 <= (a+b); endcase
 logic [5:16] vq3; always_ff @(posedge clk) begin vq3 <= ~a; vq3[b[1:0]+5] <= e; end wire [11:0] q3 = {vq3[11:16], vq3[5 +: 6]};
 assign oq0 = q0;
 assign oq1 = q1;
 assign oq2 = q2;
 assign oq3 = q3;
endmodule
