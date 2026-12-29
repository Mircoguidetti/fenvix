module k4(input logic clk,rst_n, input logic [3:0] rq, input logic [3:0][1:0] pri, input logic [7:0] tmo, output logic [1:0] w, output logic vld, output logic [3:0] starve);
 logic [3:0][7:0] age; always_ff @(posedge clk or negedge rst_n) if (!rst_n) age<='0; else foreach (age[i]) if (!rq[i]||(vld&&w==i)) age[i]<='0; else if (!(&age[i])) age[i]<=age[i]+8'd1;
 always_comb begin logic [10:0] best; best='0; w='0; vld=1'b0; for (int i=0;i<4;i++) begin starve[i]=age[i]>=tmo; if (rq[i]&&{starve[i],pri[i],age[i]}>=best) begin best={starve[i],pri[i],age[i]}; w=2'(i); vld=1'b1; end end end
endmodule
