// The sum of one ring of records: a CRC of 64 bits, kept while the records are written, that the host makes again from what it reads.
// Each head and each {mask, data} goes in from its highest bit down, so that wrong bits that are near in the memory are near in the sum too.
// Polynomial x^64 + x^4 + x^3 + x + 1, primitive (check_sum.py). It starts from the name of the ring and never goes back to it, so it also says
// how many records there were, in what order, and in which ring. The host may compare it only at a stop, with the pointer of that same stop.
package pk_sum_pkg;
  function automatic logic [63:0] fold(input logic [31:0] h);     // h times x^64
    logic [63:0] w;
    w = {32'd0, h};
    return w ^ (w << 1) ^ (w << 3) ^ (w << 4);
  endfunction
  function automatic logic [63:0] after8(input logic [63:0] s);   return {s[55:0], 8'd0} ^ fold({24'd0, s[63:56]}); endfunction
  function automatic logic [63:0] after32(input logic [63:0] s);  return {s[31:0], 32'd0} ^ fold(s[63:32]); endfunction
  function automatic logic [63:0] add64(input logic [63:0] s, x); return after32(after32(s)) ^ x; endfunction
  function automatic logic [63:0] add32(input logic [63:0] s, input logic [31:0] x); return after32(s) ^ {32'd0, x}; endfunction
  function automatic logic [63:0] add8(input logic [63:0] s, input logic [7:0] x);   return after8(s) ^ {56'd0, x}; endfunction
  function automatic logic [63:0] fold48(input logic [47:0] h);   // h times x^64
    logic [63:0] w;
    w = {16'd0, h};
    return w ^ (w << 1) ^ (w << 3) ^ (w << 4);
  endfunction
  // s times x^1024 = x^48 + x^16 + x^4 + x^3 + x: room for a whole request, which is 736 bits long with its event (check_sum.py)
  function automatic logic [63:0] after1024(input logic [63:0] s);
    logic [111:0] w;
    w = {s, 48'd0} ^ {32'd0, s, 16'd0} ^ {44'd0, s, 4'd0} ^ {45'd0, s, 3'd0} ^ {47'd0, s, 1'd0};
    return w[63:0] ^ fold48(w[111:64]);
  endfunction
  localparam logic [47:0] NAME = 48'h666e_7872_696e;              // the sum of ring r of agent a starts from {NAME, a, r}
endpackage

// Rings of a core: the words of data go by one for each beat, the head is written at the last beat.
module pk_ring_sum import pk_sum_pkg::*; #(parameter logic [7:0] RING = 0) (
  input  logic        clock, reset,
  input  logic [7:0]  id,
  input  logic        beat, first, has,     // a beat of the message; it is the first; it writes a word in the ring
  input  logic        over,                 // the message goes on after 8 beats (against the protocol): its words cover each other and are not in the sum
  input  logic        last,                 // the record is written now
  input  logic [63:0] data,
  input  logic [82:0] head,
  output logic [63:0] sum                   // of the finished records
);
  logic [63:0] run;                         // the same, with the words of the message in progress
  wire  [63:0] from = first ? sum : run;    // a message that leaves no record leaves no trace
  wire  [63:0] words = has ? add64(from, data) : from;
  always_ff @(posedge clock) begin
    if (beat) run <= words;
    if (reset) sum <= {NAME, id, RING};
    else if (last) sum <= add64(add32(over ? sum : words, {13'd0, head[82:64]}), head[63:0]);
  end
endmodule

// Ring of the answers of a bus. A request is summed by itself while it comes in, and its sum waits in its slot; the ring takes it when the answer is over,
// because the host reads only the requests that have been answered. Before each request the sum of the ring moves on by 1,024 bits, so that no bit of a request
// has the same place as a bit of another one: without this, two wrong bits in two requests in a row could cancel each other whatever the data were (review 2).
module pk_bus_sum import pk_sum_pkg::*; #(parameter int SLOTS_LOG = 6) (
  input  logic        clock, reset,
  input  logic [7:0]  id,
  input  logic        beat, first, over, last,
  input  logic [71:0] word,                 // {mask, data}
  input  logic [87:0] head,
  input  logic [SLOTS_LOG-1:0] in_slot,
  input  logic        done, now,            // an answer is over; its request is the one that ends in this cycle
  input  logic [SLOTS_LOG-1:0] slot,
  input  logic [31:0] cycle,
  output logic [63:0] sum
);
  logic [63:0] run;
  logic [63:0] request [1 << SLOTS_LOG];
  wire  [63:0] words = add64(add8(first ? 64'd0 : run, word[71:64]), word[63:0]);
  wire  [63:0] closed = add64(add32(over ? 64'd0 : words, {8'd0, head[87:64]}), head[63:0]);
  wire  [63:0] stored = request[slot];
  always_ff @(posedge clock) begin
    if (beat) run <= words;
    if (last) request[in_slot] <= closed;
    if (reset) sum <= {NAME, id, 8'd0};
    else if (done) sum <= add64(add64(after1024(sum), now ? closed : stored), {{(32-SLOTS_LOG){1'b0}}, cycle, slot});
  end
endmodule
