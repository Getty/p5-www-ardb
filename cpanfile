requires 'perl', '5.012';

requires 'Digest::MD5';
requires 'HTTP::Request';
requires 'JSON::MaybeXS', '1.004000';
requires 'LWP::UserAgent';
requires 'Moo';
requires 'MooX::Cmd', '1.002';
requires 'MooX::Options';
requires 'Path::Tiny';
requires 'Types::Standard';
requires 'URI';
requires 'namespace::clean';

on test => sub {
    requires 'Capture::Tiny';
    requires 'Test::More', '0.96';
};
