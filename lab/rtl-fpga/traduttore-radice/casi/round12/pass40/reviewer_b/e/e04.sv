// two clocks handshake cdc + pulse, async reset sync, mux by config, 3 clock
module e04(input ca, cb, arst_n, input [15:0] d, input v, output logic r, output logic [15:0] q, output logic qv, input qr, output logic [7:0] ea, eb);
 logic [2:0] ra, rb; always_ff @(posedge ca, negedge arst_n) if (!arst_n) ra<='0; else ra<={ra,1'b1}; always_ff @(posedge cb, negedge arst_n) if (!arst_n) rb<='0; else rb<={rb,1'b1};
 wire rna=ra[2], rnb=rb[2]; logic tq, ack; logic [1:0] sa; logic [2:0] sb; logic [15:0] h; assign r = tq==sa[1];
 always_ff @(posedge ca, negedge rna) if (!rna) begin tq<=0; sa<=0; h<=0; ea<=0; end else begin sa<={sa[0],ack}; if (v&r) begin tq<=~tq; h<=d; ea<=ea+1; end end
 always_ff @(posedge cb, negedge rnb) if (!rnb) begin sb<=0; ack<=0; qv<=0; q<=0; eb<=0; end else begin sb<={sb[1:0],tq}; if (qv&qr) qv<=0; if (sb[2]!=ack && (!qv||qr)) begin q<=h; qv<=1; ack<=sb[2]; eb<=eb+1; end end
endmodule
