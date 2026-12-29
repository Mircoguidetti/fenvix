// div-by-3, enable-generated clock from counter, reset by watchdog
module n2(input clk, input rst, input kick, input [7:0] d, output logic [7:0] q, output logic wdr, output o3);
 logic [1:0] c; logic h; always_ff @(posedge clk) if (rst) c<=0; else c<= c==2?0:c+1; always_ff @(negedge clk) h<=c==1; wire c3=(c==1)|h; assign o3=c3; logic [5:0] w; always_ff @(posedge clk) if (rst|kick) begin w<=0; wdr<=0; end else begin w<=w+1; wdr<=&w; end
 wire ar=rst|wdr; always_ff @(posedge c3 or posedge ar) if (ar) q<=8'h5a; else q<=q+d;
endmodule
