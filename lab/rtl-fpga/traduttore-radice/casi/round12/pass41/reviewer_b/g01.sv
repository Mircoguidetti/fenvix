// AXI-stream width converter + packed byte array with last/keep, 512 bit, partial
module g01(input logic clk, rst_n, input logic iv, il, output logic ir, input logic [63:0] ik, input logic [511:0] id, output logic ov, ol, input logic orr, output logic [7:0] ok, output logic [63:0] od, output logic [31:0] ck);
 logic [7:0][63:0] b; logic [7:0][7:0] k; logic [2:0] c, last_c; logic v, l; 
 always_comb begin last_c = 0; for (int i=0;i<8;i++) if (|k[i]) last_c = 3'(i); end
 assign ir = !v || (orr && c==last_c); assign ov = v; assign od = b[c]; assign ok = k[c]; assign ol = l && c==last_c;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin v<=0; c<=0; l<=0; k<='0; ck<='1; end else begin if (iv && ir) begin v<=1; b<=id; k<=ik; l<=il; c<=0; end else if (ov && orr) begin c <= c+3'd1; if (c==last_c) begin v<=0; c<=0; end end
  if (ov && orr) begin automatic logic [31:0] x = ck; for (int i=0;i<8;i++) if (ok[i]) begin x ^= 32'(od[8*i +: 8]); for (int j=0;j<8;j++) x = x[0] ? (x>>1) ^ 32'hEDB88320 : x>>1; end ck <= x; end end
endmodule
