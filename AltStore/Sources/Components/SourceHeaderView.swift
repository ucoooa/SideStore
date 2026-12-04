//
//  SourceHeaderView.swift
//  AltStore
//
//  Created by Riley Testut on 3/9/23.
//  Copyright © 2023 Riley Testut. All rights reserved.
//

@preconcurrency import UIKit

import Nuke

class SourceHeaderView: NibView
{
    @IBOutlet private(set) var titleLabel: UILabel!
    @IBOutlet private(set) var subtitleLabel: UILabel!
    @IBOutlet private(set) var iconImageView: UIImageView!
    @IBOutlet private(set) var websiteButton: UIButton!
    
    @IBOutlet private var websiteContentView: UIView!
    @IBOutlet private var websiteButtonContainerView: UIView!
    @IBOutlet private var websiteImageView: UIImageView!
    
    @IBOutlet private var widthConstraint: NSLayoutConstraint!
    
    override init(frame: CGRect)
    {
        super.init(frame: frame)
        
        self.initialize()
    }
    
    required init?(coder: NSCoder)
    {
        super.init(coder: coder)
        
        self.initialize()
    }
    
    private func initialize()
    {
        self.clipsToBounds = true
        self.layer.cornerRadius = 22
        
        self.iconImageView.clipsToBounds = true
        
        let fontDescriptor = UIFontDescriptor.preferredFontDescriptor(withTextStyle: .title3).withSymbolicTraits(.traitBold)!
        let titleFont = UIFont(descriptor: fontDescriptor, size: 0.0)
        self.titleLabel.font = titleFont
        
        self.websiteButton.setTitle(nil, for: .normal)
        self.websiteButton.titleLabel?.font = UIFont.preferredFont(forTextStyle: .subheadline)
        
        let imageConfiguration = UIImage.SymbolConfiguration(scale: .medium)
        let websiteImage = UIImage(systemName: "link", withConfiguration: imageConfiguration)
        self.websiteImageView.image = websiteImage
        
        self.websiteButtonContainerView.clipsToBounds = true
        self.websiteButtonContainerView.layer.cornerRadius = 14 // 22 - inset (8)
        self.websiteButtonContainerView.heightAnchor.constraint(equalToConstant: 50).isActive = true
        
        if let stackView = self.findVerticalStackView(in: self)
        {
            stackView.isLayoutMarginsRelativeArrangement = true
            stackView.layoutMargins = UIEdgeInsets(top: 14, left: 14, bottom: 14, right: 12)
        }
    }
    
    override func layoutSubviews()
    {
        super.layoutSubviews()
        
        self.iconImageView.layer.cornerRadius = self.iconImageView.bounds.midY
        
        if let titleLabel = self.websiteButton.titleLabel, self.widthConstraint.constant == 0
        {
            // Left-align website button text with subtitle by increasing width by label inset.
            let frame = self.websiteButton.convert(titleLabel.frame, from: titleLabel.superview)
            self.widthConstraint.constant = frame.minX
        }
    }
    
    private func findVerticalStackView(in view: UIView) -> UIStackView?
    {
        if let stackView = view as? UIStackView, stackView.axis == .vertical
        {
            return stackView
        }
        for subview in view.subviews
        {
            if let found = findVerticalStackView(in: subview)
            {
                return found
            }
        }
        return nil
    }
    
    func fittedHeight(forWidth width: CGFloat) -> CGFloat
    {
        // Measure the height Auto Layout needs for the current content at the target width,
        // so the header grows when the subtitle (now including the source description) wraps to more lines.
        // Fall back to the old fixed heights if measurement ever returns something unreasonably small.
        let height = self.systemLayoutSizeFitting(CGSize(width: width, height: UIView.layoutFittingCompressedSize.height)).height
        return max(height, self.websiteContentView.isHidden ? 96 : 160)
    }
}

extension SourceHeaderView
{
    func configure(for source: Source)
    {
        self.titleLabel.text = source.name
        
        // Show the source description right under the subtitle, so the About section is no longer needed.
        var subtitleParts: [String] = []
        if let subtitle = source.subtitle, !subtitle.isEmpty
        {
            subtitleParts.append(subtitle)
        }
        if let description = source.localizedDescription, !description.isEmpty
        {
            subtitleParts.append(description)
        }
        self.subtitleLabel.text = subtitleParts.isEmpty ? nil : subtitleParts.joined(separator: "\n")
        
        self.websiteImageView.tintColor = source.effectiveTintColor
        
        if let websiteURL = source.websiteURL
        {
            self.websiteButton.setTitle(websiteURL.absoluteString, for: .normal)
            
            self.websiteContentView.isHidden = false
            self.websiteImageView.isHidden = false
        }
        else
        {
            self.websiteButton.setTitle(nil, for: .normal)
            
            self.websiteContentView.isHidden = true
            self.websiteImageView.isHidden = true
        }
        
        self.iconImageView.image = nil
        if let iconURL = source.effectiveIconURL
        {
            Task { [weak self] in
                guard let self else { return }
                self.iconImageView.image = try? await ImagePipeline.shared.image(for: iconURL)
            }
        }
    }
}
