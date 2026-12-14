class TmuxDeck < Formula
  desc "Native macOS dashboard for tmux sessions on this Mac and your ssh hosts"
  homepage "https://github.com/viewtools-app/tmux-deck"
  url "https://github.com/viewtools-app/tmux-deck/archive/refs/tags/v1.1.0.tar.gz"
  sha256 "a8860fd0f6e3bee68520192413b2def7b50396b3a9b68239581fe650b9214be8"
  license "Apache-2.0"
  head "https://github.com/viewtools-app/tmux-deck.git", branch: "main"

  depends_on xcode: ["15.0", :build]
  depends_on macos: :sonoma

  def install
    ENV["SWIFT_BUILD_FLAGS"] = "--disable-sandbox"
    system "scripts/bundle.sh", buildpath
    prefix.install "Tmux Deck.app"
    (bin/"tmux-deck").write <<~SH
      #!/bin/sh
      exec open "#{opt_prefix}/Tmux Deck.app" "$@"
    SH
  end

  def caveats
    <<~EOS
      Start it with:
        tmux-deck

      To also find it in Spotlight, Launchpad and ~/Applications:
        ln -sf "#{opt_prefix}/Tmux Deck.app" ~/Applications/

      Tmux Deck needs tmux on every host it manages (brew install tmux for this Mac).
    EOS
  end

  test do
    app = prefix/"Tmux Deck.app"
    assert_predicate app/"Contents/MacOS/TmuxDeck", :executable?
    plist = app/"Contents/Info.plist"
    assert_equal "io.github.viewtools-app.tmux-deck",
                 shell_output("/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' '#{plist}'").strip
    system "codesign", "--verify", "--strict", app
  end
end
